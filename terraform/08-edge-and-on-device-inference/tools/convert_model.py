#!/usr/bin/env python3
"""
Model Conversion Tool

Converts trained models to TensorFlow Lite format with quantization
and Edge TPU compilation.
"""

import argparse
import os
import tensorflow as tf
import numpy as np


def convert_to_tflite(saved_model_path, output_path, quantization='int8'):
    """Convert SavedModel to TFLite"""
    print(f"Converting model from {saved_model_path}")
    
    converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_path)
    
    if quantization == 'int8':
        print("Applying int8 quantization...")
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
        converter.inference_input_type = tf.uint8
        converter.inference_output_type = tf.uint8
        
        # Representative dataset for quantization
        def representative_dataset():
            for _ in range(100):
                yield [np.random.rand(1, 224, 224, 3).astype(np.float32)]
        
        converter.representative_dataset = representative_dataset
        
    elif quantization == 'float16':
        print("Applying float16 quantization...")
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_types = [tf.float16]
    
    # Convert
    tflite_model = converter.convert()
    
    # Save
    with open(output_path, 'wb') as f:
        f.write(tflite_model)
    
    print(f"TFLite model saved to {output_path}")
    print(f"Model size: {len(tflite_model) / 1024 / 1024:.2f} MB")
    
    return output_path


def compile_for_edge_tpu(tflite_path, output_path):
    """Compile TFLite model for Edge TPU"""
    print(f"Compiling for Edge TPU: {tflite_path}")
    
    # Note: This requires the Edge TPU compiler to be installed
    # edgetpu_compiler -s -o output_dir input.tflite
    
    import subprocess
    
    output_dir = os.path.dirname(output_path)
    
    try:
        result = subprocess.run(
            ['edgetpu_compiler', '-s', '-o', output_dir, tflite_path],
            capture_output=True,
            text=True,
            check=True
        )
        
        print(result.stdout)
        print(f"Edge TPU model saved to {output_path}")
        
    except subprocess.CalledProcessError as e:
        print(f"Edge TPU compilation failed: {e.stderr}")
        raise
    except FileNotFoundError:
        print("Edge TPU compiler not found. Install from:")
        print("https://coral.ai/docs/edgetpu/compiler/")
        raise


def benchmark_model(tflite_path, num_runs=100):
    """Benchmark TFLite model"""
    print(f"Benchmarking model: {tflite_path}")
    
    interpreter = tf.lite.Interpreter(model_path=tflite_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    # Generate random input
    input_shape = input_details[0]['shape']
    input_data = np.random.rand(*input_shape).astype(np.float32)
    
    # Warmup
    for _ in range(10):
        interpreter.set_tensor(input_details[0]['index'], input_data)
        interpreter.invoke()
    
    # Benchmark
    import time
    latencies = []
    
    for _ in range(num_runs):
        start = time.time()
        interpreter.set_tensor(input_details[0]['index'], input_data)
        interpreter.invoke()
        latencies.append((time.time() - start) * 1000)
    
    print(f"Latency (avg): {np.mean(latencies):.2f} ms")
    print(f"Latency (p50): {np.percentile(latencies, 50):.2f} ms")
    print(f"Latency (p95): {np.percentile(latencies, 95):.2f} ms")
    print(f"Latency (p99): {np.percentile(latencies, 99):.2f} ms")


def main():
    parser = argparse.ArgumentParser(description='Convert models to TFLite')
    parser.add_argument('--saved-model', required=True, help='Path to SavedModel directory')
    parser.add_argument('--output', required=True, help='Output TFLite file path')
    parser.add_argument('--quantization', choices=['int8', 'float16', 'none'], default='int8')
    parser.add_argument('--edge-tpu', action='store_true', help='Compile for Edge TPU')
    parser.add_argument('--benchmark', action='store_true', help='Benchmark the model')
    
    args = parser.parse_args()
    
    # Convert to TFLite
    tflite_path = convert_to_tflite(
        args.saved_model,
        args.output,
        args.quantization
    )
    
    # Compile for Edge TPU
    if args.edge_tpu:
        edge_tpu_path = args.output.replace('.tflite', '_edgetpu.tflite')
        compile_for_edge_tpu(tflite_path, edge_tpu_path)
    
    # Benchmark
    if args.benchmark:
        benchmark_model(tflite_path)


if __name__ == '__main__':
    main()
