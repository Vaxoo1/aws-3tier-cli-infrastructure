# Cleanup Script Notes

Hello Viewer,  

Before executing the cleanup script, please note:  

- All variable values are **directly used** in the cleanup script.  
- I did ** not use `describe` or `query` commands ** to dynamically fetch resource IDs. This keeps the script concise and easier to read.  
- The script **does not include debugging steps** that I used while building and cleaning up the small 3-tier infra. It focuses purely on resource deletion.

-----------


## Safety & Warnings 

- This script is destructive — it will delete all listed resources in your AWS account.

- Run only in non-production/test accounts unless you are absolutely sure.

- The script uses set -euo pipefail — it will exit immediately on any error.

- Re-running the script may fail if resources are already deleted.

- Ensure all exported variables are correct before execution.


---------


## About the Project

Thank you for taking a moment to view this work!
This project was built from scratch entirely using manual CLI commands.

The same infrastructure will soon be implemented using Terraform, making it even easier to deploy, manage, and clean up.

Thanks for being a part of my infra project journey!

