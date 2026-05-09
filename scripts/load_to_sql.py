import pandas as pd
import os
import urllib
from sqlalchemy import create_engine

print("Starting ETL Load Process...")

# Define the path to the processed data directory
project_root = os.getcwd()
input_path = os.path.join(project_root, 'data', '02_processed')

# Load the cleaned CSV files into DataFrames
df_customers = pd.read_csv(os.path.join(input_path, 'customers.csv'))
df_subscriptions = pd.read_csv(os.path.join(input_path, 'subscriptions.csv'))
df_plans = pd.read_csv(os.path.join(input_path, 'plans.csv'))
df_usage = pd.read_csv(os.path.join(input_path, 'usage.csv'))

# Database connection parameters
server_name = 'LUDWIG\SQLEXPRESS'
database_name = 'subscription_based_saas'

# Build the connection 
params = urllib.parse.quote_plus(
    f"DRIVER={{SQL SERVER}};"
    f"SERVER={server_name};"
    f"DATABASE={database_name};"
    f"Trusted_Connection=yes;"
)

# Create the SQLAlchemy engine
engine = create_engine(
    f"mssql+pyodbc:///?odbc_connect={params}",
    use_setinputsizes=False
)
                       
print("\nConnecting to the SQL Server...")

df_customers.to_sql('customers', con=engine, if_exists='replace', index=False)
print("\033[92mLoaded 'customers' table successfully.\033[0m")

df_subscriptions.to_sql('subscriptions', con=engine, if_exists='replace', index=False)
print("\033[92mLoaded 'subscriptions' table successfully.\033[0m")

df_plans.to_sql('plans', con=engine, if_exists='replace', index=False)
print("\033[92mLoaded 'plans' table successfully.\033[0m")

#add color to print
df_usage.to_sql('usage', con=engine, if_exists='replace', index=False)
print("\033[92mLoaded 'usage' table successfully.\033[0m")

print("\n\033[92mETL Load Process Completed Successfully!\033[0m")

