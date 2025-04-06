# Assigment 1 sources
This assigment was one of the easier in the project, and it didn't take much time as we already had experience with bash scripting from our homework. However these are the sources we used to make sure it runs soomtly.
Useful to make sure that we are correctly passing arguments [basch scripting](https://www.baeldung.com/linux/bash-script-file-arguments) 

Some of the code was directly coppied from here and adjusted so we can parse the data properly [parse data](https://serverfault.com/questions/937281/parsing-command-output-in-bash-script)


This helped us learn how to make a post request with curl with a multi line json [multi-line json and curl](https://www.youtube.com/watch?v=Ygv0SZ8_H2I)

[create json string](https://unix.stackexchange.com/questions/714619/how-to-use-json-string-as-a-variable-in-linux)
(https://unix.stackexchange.com/questions/709091/removing-percentage-symbol)

# Assigment 2 

# Assignment 4
In Assignment 4, we successfully set up a Virtual Private Cloud (VPC) consisting of two subnets that were able to communicate with each other. To enable internet access, we attached an Internet Gateway (IGW) to the VPC and configured the appropriate route tables to ensure that traffic could flow between the subnets and the internet where necessary. Each subnet was associated with a route table that directed traffic appropriately—one for public access and one for internal communication.

As part of the assignment, we also launched an EC2 instance within one of the subnets. We cloned our application repository directly onto the instance, installed the required dependencies, and used Docker Compose to deploy the application. This involved containerizing both the backend and frontend, allowing the services to run in isolation while still working together seamlessly.

We were able to access the deployed application through the instance’s public IP, demonstrating a solid understanding of networking, routing, and Docker-based deployment in a cloud environment. 

Of course this would not have been possible without debugging, that is why we needed to attach ssh keys to the instance and see what it ran inside of it.

Here is a stackoverflow article from where we took a code snippet to make this work
[generating ssh keys](https://stackoverflow.com/questions/49743220/how-to-create-an-ssh-key-in-terraform)


# Assigment 6

This was used to understand how to do the database instance, what parametars are needed to build it. [offical terraform documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance.html)

These are the official documentats and some code snipets used or refrenced in our codebase[postgres setup for the db](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/postgresql_role.html)

This tutorial was helpful when setting up the databse and helping understand what we are doing[helpful tutortial on how to set up the db](https://spacelift.io/blog/terraform-aws-rds)

Using postgres as a production database also meant resarching about the compatable engine version of postgres, that information was found in the offical AWS documetnation. [resarching and finding compatable engine for the db](https://docs.aws.amazon.com/pdfs/AmazonRDS/latest/UserGuide/rds-ug.pdf#%5B%7B%22num%22%3A10848%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C36%2C213.893%2Cnull%5D)


We were unable to complete Assignment 6 due to issues with connecting to the EC2 instances. When working with the Git repository cloned directly via the instance’s user data script, the connection was successful. However, integrating this setup into a fully automated GitLab CI/CD pipeline proved challenging, and due to time constraints, we were unable to finalize the solution.

Our intended approach was to retrieve the EC2 IP addresses and the RDS endpoint dynamically using Terraform outputs (via terraform output > tf_output.json). These values would then be used within the gitlab-ci.yml pipeline to loop through the instances, copy the necessary files, and run the appropriate Docker images on each server. 