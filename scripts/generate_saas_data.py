import pandas as pd
import numpy as np
from faker import Faker
import random
from datetime import datetime, timedelta
import os

# Define output path for generated CSV files
output_path = "data/01_raw"
os.makedirs(output_path, exist_ok=True)  # Ensure the directory exists

# Set random seed for reproducibility
faker = Faker()
Faker.seed(42)
np.random.seed(42)
random.seed(42)

def random_date_format(d):
    # Randomly changes date string formats to simulate real-world data
    formats = [
        '%Y-%m-%d',
        '%d/%m/%Y',
        '%m-%d-%Y'
    ]
    return d.strftime(random.choice(formats))

# ===============================================================
# 1. Generate CUSTOMERS table (~550 messy rows)
# ===============================================================

# Generate unique customer IDs
num_customers = 550
customer_ids = random.sample(range(1000000, 9999999), num_customers)

# Simulate customer segments with some missing values
segments = np.random.choice( 
    [
        'Small Business',
        'Mid Market',
        'Enterprise',
        None  # Introduce some missing values     
    ],
    p = [0.60, 0.25, 0.10, 0.05], size=num_customers    
)

# Simulate customer countries with variations and some missing values
countries = np.random.choice(
    [
        'United States', 'USA', 'US', 'U.S.A',
        'United Kingdom', 'UK',
        'Canada', 'CANADA',
        'Australia', 'AU',
        'Germany', 'DE',
        None  # Introduce some missing values
    ],
    p = [
        0.20, 0.10, 0.05, 0.05,     # United States variations (40% total)
        0.10, 0.05,                 # United Kingdom variations (15% total)
        0.07, 0.03,                 # Canada variations (10% total)
        0.08, 0.05,                 # Australia variations (8% total)
        0.10, 0.07,                  # Germany variations (17% total)
        0.05                        # Missing values (5% total)
    ],
    size=num_customers
)

# Generate customer data with messy date formats and missing values
customers_data = []
for i in range(num_customers):
    start_date = datetime.now() - timedelta(days=730)
    signup_date = faker.date_between(start_date=start_date, end_date='today')
    
    customers_data.append([
        customer_ids[i],
        faker.company(),
        countries[i],
        random_date_format(signup_date), # Messy dates
        segments[i]
    ])

# Create DataFrame for CUSTOMERS table
df_customers = pd.DataFrame(customers_data, columns=['CustomerID', 'Name', 'Country', 'SignupDate', 'Segment'])


# ===============================================================
# 2. Generate PLANS table
# ===============================================================

plans_data = [
    [101, 'Basic', '$19.99'],
    [102, 'Pro', '$49.99'],
    [103, 'Elite', '$99.99']
]

df_plans = pd.DataFrame(plans_data, columns=['PlanID', 'PlanName', 'MonthlyPrice'])
plans_id = [101, 102, 103]


# ===============================================================
# 3. Generate SUBSCRIPTIONS table (~650 messy rows)
# ===============================================================

subscriptions_data = []
sub_ids = random.sample(range(1000000, 9999999), num_customers + 100)  # More subscriptions than customers to allow for multiple subscriptions per customer

sub_idx = 0
for customer_id in customer_ids:
    has_history = random.random() < 0.20  # 20% chance of having subscription history
    if has_history:
        subscriptions_data.append([
            sub_ids[sub_idx],
            customer_id,
            np.random.choice(plans_id),
            'Cancelled'  # Historical subscription
        ])
        sub_idx += 1

    subscriptions_data.append([
        sub_ids[sub_idx],
        customer_id,
        np.random.choice(plans_id),
        np.random.choice(['Active', 'Cancelled'], p=[0.85, 0.15])
    ])
    sub_idx += 1

df_subscriptions = pd.DataFrame(subscriptions_data, columns=['SubscriptionID', 'CustomerID', 'PlanID', 'Status'])

# Inject exact duplicate rows to simulate real-world data issues
duplicates = df_subscriptions.sample(n=15, random_state=42)
df_subscriptions = pd.concat([df_subscriptions, duplicates], ignore_index=True)


# ===============================================================
# 4. Generate USAGE table (6500 messy rows)
# ===============================================================

num_logs = 6500
log_ids = random.sample(range(1000000, 9999999), num_logs)

usage_weights = np.random.exponential(scale= 2.0, size=num_customers)  # Exponential distribution for usage patterns
usage_weights /= usage_weights.sum()  # Normalize to sum to 1

# Simulate usage logs with more logs for customers with higher usage weights
log_customers = np.random.choice(customer_ids, size=num_logs, p=usage_weights)
features_list = ['Dashboard', 'Reporting', 'Export', 'API Access', 'User Management', 'Analytics', 'Settings']

usage_data = []
for i in range(num_logs):
    cust_id = log_customers[i]
    log_date = faker.date_between(start_date='-2y', end_date='today')

    # Generate realistic minutes but inject negative numbers 2% of the time to simulate data issues
    minutes = int(np.random.lognormal(mean=2.5, sigma=1.0))  # Log-normal distribution for usage time
    if minutes < 1: minutes = 1  # Ensure minimum usage time is 1 minute
    if random.random() < 0.02: minutes = minutes * -1

    # Inject null features 3% of the time to simulate missing data
    if random.random() < 0.03:
        features_used = np.nan
    else:
        num_features = random.choices([1, 2, 3, 4], weights=[0.5, 0.3, 0.15, 0.05])[0]
        features_used = ", ".join(random.sample(features_list, num_features))

    usage_data.append([
        log_ids[i],
        cust_id,
        random_date_format(log_date),  # Messy date formats
        minutes,
        features_used
    ])

df_usage = pd.DataFrame(usage_data, columns=['LogID', 'CustomerID', 'Date', 'MinutesActive', 'FeaturesUsed'])
    

# ===============================================================
# Save generated data to CSV files
# ===============================================================

df_customers.to_csv(f"{output_path}/customers_raw.csv", index=False, na_rep='')
df_plans.to_csv(f"{output_path}/plans_raw.csv", index=False, na_rep='')
df_subscriptions.to_csv(f"{output_path}/subscriptions_raw.csv", index=False, na_rep='')
df_usage.to_csv(f"{output_path}/usage_raw.csv", index=False, na_rep='')

print("Data generation complete. CSV files created: customers_raw.csv, plans_raw.csv, subscriptions_raw.csv, usage_raw.csv")


