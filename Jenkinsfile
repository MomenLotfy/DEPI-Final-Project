pipeline {
    agent { label 'worker' }

    parameters {
        string(name: 'ALLOWED_SSH_CIDR', defaultValue: '', description: 'Jenkins worker public IP, e.g. 203.0.113.10/32')
    }

    environment {
        TF_VAR_allowed_ssh_cidr = "${params.ALLOWED_SSH_CIDR}"
    }

    stages {
        stage('Setup') {
            steps {
                script {
                    checkout scm
                }
            }
        }

        stage('Build Infrastructure') {
            steps {
                script {
                    sh '''
                        cd terraform
                        terraform init -input=false
                        terraform plan -input=false -out=tfplan
                        terraform apply -input=false tfplan
                    '''
                }
            }
        }

        stage('Build and Push Docker Image') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'DockerHub', passwordVariable: 'DOCKER_PASSWORD', usernameVariable: 'DOCKER_USERNAME')]) {
                        sh '''
                            echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
                            ansible-playbook -i inventory.ini ansible-playbook.yml -e build_number=${BUILD_NUMBER}
                        '''
                    }
                }
            }
        }

        stage('Deploy ArgoCD with Helm') {
            steps {
                script {
                    echo "Deploying ArgoCD using Helm..."
                    sh '''
                        ls -la
                        if [ -d "k8s/helm/ArgoCD" ]; then
                            cd k8s/helm/ArgoCD
                            ./deploy-argocd-minikube.sh
                        else
                            echo "Directory k8s/helm/ArgoCD does not exist!"
                            exit 1
                        fi
                    '''
                }
            }
        }

        stage('Create ArgoCD Application') {
            steps {
                script {
                    echo "Creating ArgoCD Application..."
                    sh '''
                        # Apply the ArgoCD application configuration
                        cd k8s/helm/ArgoCD
                        kubectl apply -f argocd-app.yaml
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Please check the logs for errors.'
        }
    }
}
