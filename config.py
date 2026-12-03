
import os

BASE_DIR=os.path.dirname(os.path.abspath(__file__))
csv_file=os.path.join(BASE_DIR, 'raw_data')
os.makedirs(csv_file, exist_ok=True)
project_id = 'YOUR_GCP_PROJECT_ID'
dataset_name='Bronze_layer'