** Script Execution Method (Important) **
This infrastructure project is created using manual AWS CLI commands only.
This is my first infrastructure project, and it was intentionally built via CLI to 
develop a strong understanding of AWS fundamentals and resource dependencies.

To share variable values between scripts, output redirection is used to write 
values into an environment file:

       >> test.env
Each script appends required variables to the 'test.env' file, which is then sourced by subsequent scripts.


- Important 
All scripts must be executed using the ' ./ ' command.

     ./script-files.sh

Running scripts using 'bash scripts.sh' may prevent environment variables from being shared correctly between scripts.


** Project Overview **

Hello Viewers :)

This project demonstrates a manual small 3-tier infrastructure setup using AWS CLI.

This is my first complete infrastructure project, and it focues on understanding AWS services at a low level rather than using automation tools.

The project includes:
* VPC and networking
* Bastion host
* Private EC2 instances
* SSH access using ProxyJump

This project does not use Terraform or CloudFormation.
All resources are created intentionally via AWS CLI to demonstrate hands-on AWS knowledge.


** Key-Pair Requirement (Very Important) **
This project uses SSH access, which requires an AWS Key-Pair.

- AWS Key-Pair are user-specific.
You must use your own Key-Pair, not the one referenced in this repository.



** Files Where You Must Replace the Key-Pair **

Please update the key-pair name in the following scripts:

- 08-iam-lt-asg.sh
* Replace:
       vod-key      
  with your own Key-Pair name

        
- 11-bastion-ec2.sh
* Replace:
      vod-key
 with your own Key-Pairname

Failure to do this will result in SSH access failure.


** SSH Bastion ProxyJump  **
In this project, SSH access is configured using:
    ~/.ssh/config

This method is :
* Better than repeatedly using ' ssh -i '
* Cleaner for multi-hop SSH (Bastion --> Private EC2)

This is not the most secure production method.



** Future Improvement **
In upcoming projects, I will demonstrates AWS Systems Manager (SSM) Session Manager, which :

* Does not require SSH
* Eliminates Key-Pair management
* Removes the need for Bastion hosts
* Is more secure and production-ready

 



** Challenges and Learning Experience **
Building this project took serveral weeks to complete.
As this was my first end-to-end infrastructure project, I intentionally worked
through multiple challenges instead of relying on shortcuts.

During development, I encountered and resolved issue related to:

* AWS CLI command erros and missing dependencies
* Resource integration across networking, EC2,IAM and RDS
* Debugging permission and connectivity failures
* Safely dismantling (Cleaning Up) resources to avoid orphaned services and unexpected costs

Working through these obstacles helps strengthen my understanding of:

* AWS service dependencies
* Infrastructure lifecycle management (create---> validate ----> destroy)
* Reading AWS error messages and fixing root causes

This project represents a deliberate learning process, not quick setup, and it laid a strong foundation for future automation using Terraform and AWS SSM.
