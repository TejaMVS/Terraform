This module creates a EC2 server in AWS

## Inputs :
* ami_id - (Required), string, user must provide ami_id 
* instance_type - (Required), string, user must provide instance_type
* environment - (Required), string, user must provide environment
* project - (Required), string, user must provide project name
* tags - (Optional), map, user can provide the tags 

## Ouputs 
* instance_id - ID of the instance created 
* public_ip - public ip of the instance created
* private_ip - private ip of the instance created