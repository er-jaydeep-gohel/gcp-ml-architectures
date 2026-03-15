#!/usr/bin/env python3
"""
Graph ML & GNN Test Application

This script demonstrates:
1. Creating sample graph data (nodes and edges)
2. Computing graph features
3. Simulating GNN training
4. Performing node classification and link prediction
"""

import os
import sys
import argparse
import random
from datetime import datetime, date
from google.cloud import bigquery


def create_sample_graph(project_id, dataset_id, num_users=100):
    """Create sample social network graph"""
    print(f"\nCreating sample graph with {num_users} users...")
    
    client = bigquery.Client(project=project_id)
    
    # Create nodes (users)
    locations = ["NYC", "SF", "LA", "Chicago", "Boston"]
    interests_pool = ["sports", "tech", "music", "travel", "food", "art"]
    
    nodes = []
    for user_id in range(1, num_users + 1):
        node = {
            "user_id": user_id,
            "age": random.randint(18, 65),
            "location": random.choice(locations),
            "interests": random.sample(interests_pool, k=random.randint(1, 3)),
            "created_at": datetime.utcnow().isoformat()
        }
        nodes.append(node)
    
    # Insert nodes
    nodes_table = f"{project_id}.{dataset_id}.nodes"
    errors = client.insert_rows_json(nodes_table, nodes)
    if errors:
        print(f"Errors inserting nodes: {errors}")
    else:
        print(f"Successfully created {len(nodes)} nodes")
    
    # Create edges (friendships)
    edges = []
    for user_id in range(1, num_users + 1):
        # Each user has 2-5 friends
        num_friends = random.randint(2, 5)
        friends = random.sample(range(1, num_users + 1), k=num_friends)
        
        for friend_id in friends:
            if friend_id != user_id:
                edge = {
                    "user_id_1": user_id,
                    "user_id_2": friend_id,
                    "friendship_date": date(2023, random.randint(1, 12), random.randint(1, 28)).isoformat(),
                    "weight": random.uniform(0.5, 1.0)
                }
                edges.append(edge)
    
    # Insert edges
    edges_table = f"{project_id}.{dataset_id}.edges"
    errors = client.insert_rows_json(edges_table, edges)
    if errors:
        print(f"Errors inserting edges: {errors}")
    else:
        print(f"Successfully created {len(edges)} edges")
    
    return len(nodes), len(edges)


def compute_graph_features(project_id, dataset_id):
    """Compute graph features (degree, centrality)"""
    print(f"\nComputing graph features...")
    
    client = bigquery.Client(project=project_id)
    
    # Compute degree (number of friends per user)
    query = f"""
    SELECT 
        user_id_1 as user_id,
        COUNT(*) as degree
    FROM `{project_id}.{dataset_id}.edges`
    GROUP BY user_id_1
    ORDER BY degree DESC
    LIMIT 10
    """
    
    results = client.query(query).result()
    
    print("Top 10 users by degree:")
    for row in results:
        print(f"  User {row.user_id}: {row.degree} friends")


def simulate_gnn_training(project_id, dataset_id):
    """Simulate GNN training"""
    print(f"\nSimulating GNN training...")
    
    # Simulate training metrics
    epochs = 100
    print(f"Training GNN for {epochs} epochs...")
    
    for epoch in range(0, epochs, 10):
        train_loss = 1.0 / (epoch + 1) + random.uniform(-0.1, 0.1)
        val_loss = 1.0 / (epoch + 1) + random.uniform(-0.05, 0.15)
        train_acc = min(0.95, 0.5 + (epoch * 0.005) + random.uniform(-0.02, 0.02))
        val_acc = min(0.93, 0.5 + (epoch * 0.0045) + random.uniform(-0.02, 0.02))
        
        print(f"  Epoch {epoch}: train_loss={train_loss:.4f}, val_loss={val_loss:.4f}, "
              f"train_acc={train_acc:.4f}, val_acc={val_acc:.4f}")
    
    print(f"\nTraining complete! Final validation accuracy: {val_acc:.4f}")


def node_classification(project_id, dataset_id, user_id=1):
    """Predict user interests using GNN"""
    print(f"\nNode Classification: Predicting interests for User {user_id}...")
    
    client = bigquery.Client(project=project_id)
    
    # Get user's friends
    query = f"""
    SELECT 
        n.user_id,
        n.interests
    FROM `{project_id}.{dataset_id}.edges` e
    JOIN `{project_id}.{dataset_id}.nodes` n ON e.user_id_2 = n.user_id
    WHERE e.user_id_1 = {user_id}
    """
    
    results = client.query(query).result()
    
    # Aggregate interests from friends
    all_interests = []
    for row in results:
        all_interests.extend(row.interests)
    
    # Count interest frequencies
    interest_counts = {}
    for interest in all_interests:
        interest_counts[interest] = interest_counts.get(interest, 0) + 1
    
    # Predict top interests
    predicted_interests = sorted(interest_counts.items(), key=lambda x: x[1], reverse=True)[:3]
    
    print(f"Predicted interests for User {user_id}:")
    for interest, count in predicted_interests:
        confidence = count / len(all_interests) if all_interests else 0
        print(f"  {interest}: {confidence:.2f} confidence")
    
    # Record prediction
    prediction_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "user_id": user_id,
        "prediction_type": "node_classification",
        "predicted_interests": [i[0] for i in predicted_interests],
        "recommended_friends": [],
        "confidence": predicted_interests[0][1] / len(all_interests) if all_interests and predicted_interests else 0
    }
    
    predictions_table = f"{project_id}.{dataset_id}.predictions"
    errors = client.insert_rows_json(predictions_table, [prediction_data])
    if errors:
        print(f"Errors inserting prediction: {errors}")
    
    return [i[0] for i in predicted_interests]


def link_prediction(project_id, dataset_id, user_id=1):
    """Recommend friends using GNN embeddings"""
    print(f"\nLink Prediction: Recommending friends for User {user_id}...")
    
    client = bigquery.Client(project=project_id)
    
    # Get user's current friends
    query = f"""
    SELECT user_id_2 as friend_id
    FROM `{project_id}.{dataset_id}.edges`
    WHERE user_id_1 = {user_id}
    """
    
    results = client.query(query).result()
    current_friends = set(row.friend_id for row in results)
    
    # Simulate embedding similarity (in practice, this would use actual GNN embeddings)
    # Recommend users with similar interests
    query = f"""
    SELECT 
        n1.user_id,
        n1.interests as user_interests,
        n2.user_id as potential_friend,
        n2.interests as friend_interests
    FROM `{project_id}.{dataset_id}.nodes` n1
    CROSS JOIN `{project_id}.{dataset_id}.nodes` n2
    WHERE n1.user_id = {user_id} AND n2.user_id != {user_id}
    LIMIT 100
    """
    
    results = client.query(query).result()
    
    # Compute similarity (Jaccard similarity of interests)
    recommendations = []
    for row in results:
        if row.potential_friend not in current_friends:
            user_interests = set(row.user_interests)
            friend_interests = set(row.friend_interests)
            
            if user_interests and friend_interests:
                similarity = len(user_interests & friend_interests) / len(user_interests | friend_interests)
                recommendations.append((row.potential_friend, similarity))
    
    # Sort by similarity
    recommendations.sort(key=lambda x: x[1], reverse=True)
    top_recommendations = recommendations[:5]
    
    print(f"Top 5 friend recommendations for User {user_id}:")
    for friend_id, similarity in top_recommendations:
        print(f"  User {friend_id}: {similarity:.2f} similarity")
    
    # Record prediction
    prediction_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "user_id": user_id,
        "prediction_type": "link_prediction",
        "predicted_interests": [],
        "recommended_friends": [r[0] for r in top_recommendations],
        "confidence": top_recommendations[0][1] if top_recommendations else 0
    }
    
    predictions_table = f"{project_id}.{dataset_id}.predictions"
    errors = client.insert_rows_json(predictions_table, [prediction_data])
    if errors:
        print(f"Errors inserting prediction: {errors}")
    
    return [r[0] for r in top_recommendations]


def main():
    parser = argparse.ArgumentParser(description='Graph ML & GNN Test')
    parser.add_argument('--project-id', required=True, help='GCP Project ID')
    parser.add_argument('--dataset-id', required=True, help='BigQuery Dataset ID')
    parser.add_argument('--num-users', type=int, default=100, help='Number of users to create')
    parser.add_argument('--user-id', type=int, default=1, help='User ID for predictions')
    
    args = parser.parse_args()
    
    print("=" * 80)
    print("Graph ML & GNN Test")
    print("=" * 80)
    
    # Step 1: Create sample graph
    num_nodes, num_edges = create_sample_graph(args.project_id, args.dataset_id, args.num_users)
    
    # Step 2: Compute graph features
    compute_graph_features(args.project_id, args.dataset_id)
    
    # Step 3: Simulate GNN training
    simulate_gnn_training(args.project_id, args.dataset_id)
    
    # Step 4: Node classification
    predicted_interests = node_classification(args.project_id, args.dataset_id, args.user_id)
    
    # Step 5: Link prediction
    recommended_friends = link_prediction(args.project_id, args.dataset_id, args.user_id)
    
    # Summary
    print("\n" + "=" * 80)
    print("Graph ML Summary")
    print("=" * 80)
    print(f"Graph Size: {num_nodes} nodes, {num_edges} edges")
    print(f"User {args.user_id} Predicted Interests: {', '.join(predicted_interests)}")
    print(f"User {args.user_id} Friend Recommendations: {', '.join(map(str, recommended_friends))}")
    print("=" * 80)
    
    sys.exit(0)


if __name__ == '__main__':
    main()
