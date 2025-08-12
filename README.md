# AWS Tools

A collection of AWS CLI scripts and tools for managing AWS resources, IAM users, and security auditing.

## Tools Included

### IAM User Management
- `export-iam-users-groups-policies.sh` - Comprehensive export of IAM users, their groups, and all attached policies (both attached and inline)

## Usage

### Prerequisites
- AWS CLI installed and configured
- Appropriate AWS permissions to list IAM users, groups, and policies

### Running the Script

```bash
# Make script executable
chmod +x export-iam-users-groups-policies.sh

# Export detailed IAM user information
./export-iam-users-groups-policies.sh
```

## Output

The script generates a CSV file that can be opened in Excel or other spreadsheet applications:

- `iam_users_groups_policies.csv` - Detailed breakdown of users, groups, and policies with admin status detection

## Security Notes

- These scripts only read IAM information, they don't modify any AWS resources
- Ensure you have appropriate permissions before running
- Review the generated CSV files for security auditing purposes

## Contributing

Feel free to submit pull requests or issues for improvements or additional tools.
