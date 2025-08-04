pipeline {
    agent { label 'worker' }

    options {
        // Prevent concurrent validation runs from competing for workspace resources.
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }


        stage('Terraform Format Check') {
            steps {
                sh '''
                    set -euo pipefail
                    terraform fmt -check -recursive -diff terraform/
                '''
            }
        }

        stage('Terraform Validation') {
            steps {
                sh '''#!/bin/bash
                    set -euo pipefail

                    cd terraform

                    # Initialize providers without configuring or accessing a remote backend.
                    terraform init -backend=false -input=false -lockfile=readonly

                    # Validate configuration syntax and provider schemas only.
                    terraform validate
                '''
            }
        }

        stage('Helm Validation') {
            steps {
                sh '''#!/bin/bash
                    set -euo pipefail

                    # Lint the chart and render manifests without deploying them.
                    helm lint k8s/helm/app

                    helm template to-do-app k8s/helm/app \
                        --set ingress.enabled=true \
                        --set image.tag=ci-validation \
                        > /tmp/to-do-app-rendered.yaml

                    test -s /tmp/to-do-app-rendered.yaml
                '''
            }
        }

        stage('Ansible Syntax Validation') {
            steps {
                sh '''#!/bin/bash
                    set -euo pipefail

                    # Use a temporary local inventory; no EC2 inventory or SSH connection is needed.
                    printf '[app_servers]\\nlocalhost ansible_connection=local\\n' \
                        > /tmp/ansible-ci-inventory.ini

                    ansible-playbook \
                        --syntax-check \
                        -i /tmp/ansible-ci-inventory.ini \
                        -e build_number=ci-validation \
                        ansible-playbook.yml

                    rm -f /tmp/ansible-ci-inventory.ini
                '''
            }
        }
    }


        stage('Security Scanning (optional)') {
            steps {
                sh '''
                    set -euo pipefail

                    if command -v tfsec >/dev/null 2>&1; then
                        tfsec terraform --no-color --soft-fail
                    else
                        echo "tfsec not installed - skipping"
                    fi

                    if command -v hadolint >/dev/null 2>&1 && [ -f Dockerfile ]; then
                        hadolint Dockerfile || true
                    else
                        echo "hadolint or Dockerfile not available - skipping"
                    fi
                '''
            }
        }

    post {
        success {
            echo 'All configuration validation stages passed. No infrastructure or deployment was executed.'
        }

        failure {
            echo 'Validation failed. Review the stage logs; no deployment was attempted.'
        }

        always {
            echo 'CI validation pipeline finished.'
        }
    }
}
