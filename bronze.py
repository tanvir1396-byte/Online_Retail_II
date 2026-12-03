
import pandas as pd
import pandas_gbq
import config
import glob
import os
from datetime import datetime, timezone

# Find CSV files
files = sorted(
    glob.glob(os.path.join(config.csv_file, '*.csv'))
)

# BigQuery configuration
project_id = config.project_id
dataset_name = config.dataset_name

bronze_table = f'{dataset_name}.extracted_online_retail'
tracking_table = f'{dataset_name}.file_load_tracking'

# Check previously loaded files
query = f"""
SELECT file_name
FROM `{project_id}.{tracking_table}`
WHERE status = 'loaded'
"""

loaded_data = pandas_gbq.read_gbq(
    query,
    project_id=project_id
)

loaded_files = set(loaded_data['file_name'])

# First load or subsequent load
first_load = len(loaded_files) == 0

# Process files
for file in files:

    file_name = os.path.basename(file)

    # Skip previously loaded files
    if file_name in loaded_files:
        print(f"Skipping: {file_name}")
        continue

    print(f"New file found: {file_name}")

    try:
        # Read CSV
        df = pd.read_csv(file, encoding='latin1')

        # Clean column names
        df.columns = df.columns.str.replace(
            r'[\.\s\(\)]+', '_', regex=True
        ).str.strip('_')

        # First load: replace
        # Next loads: append
        if first_load:
            action = 'replace'
        else:
            action = 'append'

        # Load into Bronze
        pandas_gbq.to_gbq(
            df,
            project_id=project_id,
            destination_table=bronze_table,
            if_exists=action
        )

        # After first successful Bronze load
        first_load = False

        # Update tracking table
        tracking_data = pd.DataFrame([{
            'file_name': file_name,
            'status': 'loaded',
            'loaded_at': datetime.now(timezone.utc),
            'row_count': len(df)
        }])

        pandas_gbq.to_gbq(
            tracking_data,
            project_id=project_id,
            destination_table=tracking_table,
            if_exists='append'
        )

        loaded_files.add(file_name)

        print(f"Successfully loaded: {file_name}")
        print(f"Rows: {len(df)}")

    except Exception as e:

        print(f"Error loading {file_name}: {e}")

        failed_data = pd.DataFrame([{
            'file_name': file_name,
            'status': 'failed',
            'loaded_at': datetime.now(timezone.utc),
            'row_count': 0
        }])

        pandas_gbq.to_gbq(
            failed_data,
            project_id=project_id,
            destination_table=tracking_table,
            if_exists='append'
        )
