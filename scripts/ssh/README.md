** SSH Access Using Bastion Host **

This document explains how to configure SSH access to private EC2 instances using a Bastion host and the ~/.ssh/config file.

** Requirements **

- Bastion EC2 instance with a public IP

- Private EC2 instances launched in a private subnet

- Private EC2 instances must be reachable from the Bastion

- SSH key-pair (.pem) downloaded and secured


** Step 0: Secure SSH File **
     chmod 400 <key-pair>.pem
     chmod 600 ~/.ssh/config

SSH will fail if permissions are too open



** Step 1: Configure SSH Client **
Edit your SSH config file:
       nano ~/.ssh/config

Add the following configuration:

````ssh

Host bastion
    HostName <BASTION_PUBLIC_IP>
    User ec2-user
    IdentityFile /home/user/<key-pair>.pem

Host app-ec2-1
    HostName <PRIVATE_APP_EC2_IP>
    User ec2-user
    IdentityFile /home/user/<key-pair>.pem
    ProxyJump bastion

Host app-ec2-2
    HostName <PRIVATE_APP_EC2_IP>
    User ec2-user
    IdentityFile /home/user/<key-pair>.pem
    ProxyJump bastion

save and exit
   Note:
   * Amazon Linux ---> ec2-user
   * Ubuntu ----> ubuntu




** Step 2: Connect to Bastion **
    ssh bastion
This connects to the Bastion EC2 instance.

- You can also run commands without logging in
    ssh bastion "ping -c 3 google.com"
    ssh bastion "sudo yum install nginx -y"

This command helps verify outbound internet connectivity via the IGW

** Step 3: Jump to Private EC2 **

    ssh app-ec2-1
This will:
Connect to the Bastion

Automatically jump to the private EC2 instance

** Step 4: Connect to RDS from Private EC2 **
Note : You do not SSH into RDS
You connect to RDS from a private EC2 instance over the database port    

    ssh app-ec2-1 
    sudo yum install -y mariadb105-server-utils.x86_64
    mysql -h <db-instance-endpoint> -P 3306 -u "$NAME" -p
   
Enter the password when prompted.

Database credentials can be:
    * stored in test.env file


** Important Notes **

- Replace the key-pair name with your own

- Replace IP addresses accordingly

- This method avoids repeatedly using ssh -i



** SSH Security Notice **

This SSH method is suitable for learning and controlled environments.
For production environments, AWS SSM Session Manager is recommended.


** Dynamic IP Notice (Important) **

This project does not use Elastic IPs (EIP).

* Bastion EC2 uses a dynamic public IP

* AWS may change the public IP if:
   - Instance is stopped or terminated
   - Network connection is reset

If the IP changes:

* Update the Bastion public IP in ~/.ssh/config

* Update the SSH source IP in the security group
