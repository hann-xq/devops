# Assigment 1 sources
This assigment was one of the easier in the project, and it didn't take much time as we already had experience with bash scripting from our homework. However these are the sources we used to make sure it runs soomtly.
Useful to make sure that we are correctly passing arguments [basch scripting](https://www.baeldung.com/linux/bash-script-file-arguments) 

Some of the code was directly coppied from here and adjusted so we can parse the data properly [parse data](https://serverfault.com/questions/937281/parsing-command-output-in-bash-script)


This helped us learn how to make a post request with curl with a multi line json [multi-line json and curl](https://www.youtube.com/watch?v=Ygv0SZ8_H2I)

[create json string](https://unix.stackexchange.com/questions/714619/how-to-use-json-string-as-a-variable-in-linux)
(https://unix.stackexchange.com/questions/709091/removing-percentage-symbol)

# Assignment 2. Containerization of the applications 

For this assignment, there are 5 containers running in our docker compose: database, php-backend, nginx-webserver, seeder-app, and frontend. The command `./dockerize.sh build` can be used to build the docker images for this assignment, and subsequently, we can use the dockerize script to run and stop the application with the corresponding argument.

How we set it up:

**Database**

- Use postgres image
- Database name, user, and password set as variables in the docker compose, making sure they are the same as in the php-backend. 
- Healthcheck [1] is added to make sure the database is healthy

A problem we had when setting this up is that there was an error "role "root" does not exist". We solved that problem by adding `PGUSER: postgres` as a variable, solution found here [2]

**PHP backend**

- Build context is the `backend/` directory
- Depends on the database, meaning it runs after the database is finished and healthy.
- In the Dockerfile in the backend directory, we used an entrypoint, that executes `php artisan migrate` after running `php-fpm`, so that the PostgreSQL database is created.
- We added an `.env.example` file to use as a template to creating an `.env` file, to use in the Dockerfile

**nginx webserver**

- Use the `nginx.conf` file to configure the connection of the webserver to the PHP application and mapping it on the default.conf file in the NGINX image
- Executes after checking the PHP backend is running and healthy

**Seeder app**

- Use a Dockerfile to execute the `add_data.sh` script, and have a build context of the `seed-application` directory
- Use an environment variable to pass the webserver URL to the script[3]
- Execute after the webserver is running and healthy, so that it can make POST requests to the server

**Frontend**

- Map the `dist` folder from running `npm run build` to NGINX. It is on port 8080

[1]: <https://laurent-bel.medium.com/waiting-for-postgresql-to-start-in-docker-compose-c72271b3c74a>
[2]: <https://github.com/peter-evans/docker-compose-healthcheck/issues/16#issuecomment-1913115843>
[3]: <https://docs.docker.com/compose/how-tos/environment-variables/set-environment-variables/>

# Assignment 3. Continuous Integration

The pipeline create for this assignment consists of 3 stages: install, test, and build. 

In the `install` stage, there are two jobs separating the download of the necessary softwares and dependencies for the backend and frontend. These files are cached to make the subsequent jobs in the pipeline execute faster.

In the `install-backend` job, we decided to set up the SQLite database used for testing locally. To do this, we have an `.env.example` file, and copying the contents of it to create an `.env` file. Then, we use the `sed` command (with help of chatGPT) to add the `DB_CONNECTION` and `DB_DATABASE` variables to the `.env` file.

The `test` stage is for testing the backend PHP application, using `php artisan test` and the given php tests.

Lastly, the `build` stage is for building the fronend application using `npm run build`, with the artifacts from it being the `dist` folder.

# Assignment 4. Create an infrastructure to run the application
[generating ssh keys](https://stackoverflow.com/questions/49743220/how-to-create-an-ssh-key-in-terraform)


# Assignment 5. Automate the deployment of applications (Continuous Deployment)

To start, we added 2 jobs in the build stage to build the backend and seed application Docker images after authenticating with the GitLab container registry [4]. After that, both images are pushed to the registry [5]

Next, we connect to the EC2 instance using SSH (code inspired by this [6]). The key pair we use here is generated in the terraform script `main.tf`. The private key is generate and put into a `key.pem` file, which we can copy and paste it in the `SSH_PRIVATE_KEY` [7] variable on GitLab. The terraform script also prints out the IP address of the EC2 instance. To run the deploy-backend job, we need to add that variable before running the job, with key "EC2_IP", and value is the IP address.

Inside the deploy-backend job, copy the docker-compose file with only the backend images and the `nginx.conf` file to be able to run these images inside the EC2 instance, reusing the built images that were built earlier during the build stage. [8]

After creating the backend, we need to build the frontend again to have the new built `dist` folder with the specific IP address of the EC2 instance that we just created. To do this, we used an environment in Vite in the javascript file in the frontend. [9] So, we have the build-frontend-again job to make it easier to do the rebuilding, and the artifact of the job will be then used in the deploy-frontend job. 

For deploying the frontend, we decided to use a S3 bucket in AWS, as we learned it to be reliable method to host static websites. For this job, we need to pass a variable with key "S3_BUCKET_NAME" before running the job. The value for this variable is printed after running terraform apply as "s3_website_url". 

[4]: <https://docs.gitlab.com/user/packages/container_registry/authenticate_with_container_registry/>
[5]: <https://docs.gitlab.com/user/packages/container_registry/build_and_push_images/>
[6]: <https://gitlab.com/-/snippets/1952152>
[7]: <https://docs.gitlab.com/ci/jobs/ssh_keys/>
[8]: <https://www.baeldung.com/ops/docker-compose-local-image>
[9]: <https://vite.dev/guide/env-and-mode>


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