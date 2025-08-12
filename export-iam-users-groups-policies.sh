#!/bin/bash

# Export IAM Users with Groups and Group Policies
# This script exports all IAM users, their groups, and the policies attached to those groups

echo "Username,GroupName,GroupPolicyName,PolicyType,IsAdmin,AdminReason" > iam_users_groups_policies.csv

# Get all users
users=$(aws iam list-users --query 'Users[*].UserName' --output text)

for user in $users; do
    echo "Processing user: $user"
    
    # Get groups for this user
    groups=$(aws iam list-groups-for-user --user-name "$user" --query 'Groups[*].GroupName' --output text)
    
    if [ -z "$groups" ]; then
        # User is not in any groups, check direct policies
        echo "$user,No Groups,Direct User Policies,Direct,false,No groups or admin policies" >> iam_users_groups_policies.csv
    else
        # Process each group
        for group in $groups; do
            echo "  Processing group: $group"
            
            # Get attached policies for this group
            attached_policies=$(aws iam list-attached-group-policies --group-name "$group" --query 'AttachedPolicies[*].PolicyName' --output text)
            
            if [ -z "$attached_policies" ]; then
                echo "$user,$group,No Attached Policies,Group,false,No policies attached to group" >> iam_users_groups_policies.csv
            else
                # Process each attached policy
                for policy in $attached_policies; do
                    is_admin="false"
                    admin_reason=""
                    
                    # Check if this is an admin policy
                    if [[ "$policy" == *"Administrator"* ]] || [[ "$policy" == *"Admin"* ]]; then
                        is_admin="true"
                        admin_reason="Admin policy: $policy"
                    fi
                    
                    echo "$user,$group,$policy,Attached,$is_admin,$admin_reason" >> iam_users_groups_policies.csv
                done
            fi
            
            # Get inline policies for this group
            inline_policies=$(aws iam list-group-policies --group-name "$group" --query 'PolicyNames[*]' --output text)
            
            if [ ! -z "$inline_policies" ]; then
                for policy in $inline_policies; do
                    is_admin="false"
                    admin_reason=""
                    
                    # Check if this is an admin policy
                    if [[ "$policy" == *"Administrator"* ]] || [[ "$policy" == *"Admin"* ]]; then
                        is_admin="true"
                        admin_reason="Admin inline policy: $policy"
                    fi
                    
                    echo "$user,$group,$policy,Inline,$is_admin,$admin_reason" >> iam_users_groups_policies.csv
                done
            fi
        done
    fi
    
    # Also check for direct user policies
    direct_attached_policies=$(aws iam list-attached-user-policies --user-name "$user" --query 'AttachedPolicies[*].PolicyName' --output text)
    
    if [ ! -z "$direct_attached_policies" ]; then
        for policy in $direct_attached_policies; do
            is_admin="false"
            admin_reason=""
            
            # Check if this is an admin policy
            if [[ "$policy" == *"Administrator"* ]] || [[ "$policy" == *"Admin"* ]]; then
                is_admin="true"
                admin_reason="Direct admin policy: $policy"
            fi
            
            echo "$user,Direct User Policy,$policy,Direct Attached,$is_admin,$admin_reason" >> iam_users_groups_policies.csv
        done
    fi
    
    # Check for inline user policies
    direct_inline_policies=$(aws iam list-user-policies --user-name "$user" --query 'PolicyNames[*]' --output text)
    
    if [ ! -z "$direct_inline_policies" ]; then
        for policy in $direct_inline_policies; do
            is_admin="false"
            admin_reason=""
            
            # Check if this is an admin policy
            if [[ "$policy" == *"Administrator"* ]] || [[ "$policy" == *"Admin"* ]]; then
                is_admin="true"
                admin_reason="Direct admin inline policy: $policy"
            fi
            
            echo "$user,Direct User Policy,$policy,Direct Inline,$is_admin,$admin_reason" >> iam_users_groups_policies.csv
        done
    fi
done

echo "Export completed! Check iam_users_groups_policies.csv"
echo ""
echo "Summary of admin users:"
grep "true" iam_users_groups_policies.csv | cut -d',' -f1 | sort | uniq
