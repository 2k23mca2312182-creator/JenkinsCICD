pipeline {
    agent any

    environment {
        ARM_CLIENT_ID       = credentials('AZURE_CLIENT_ID')
        ARM_CLIENT_SECRET   = credentials('AZURE_CLIENT_SECRET')
        ARM_TENANT_ID       = credentials('AZURE_TENANT_ID')
        ARM_SUBSCRIPTION_ID = credentials('AZURE_SUBSCRIPTION_ID')
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                bat 'terraform init'
            }
        }

        stage('Terraform Plan') {
            steps {
                bat '''
                    terraform plan ^
                      -var "subscription_id=%ARM_SUBSCRIPTION_ID%" ^
                      -var "client_id=%ARM_CLIENT_ID%" ^
                      -var "client_secret=%ARM_CLIENT_SECRET%" ^
                      -var "tenant_id=%ARM_TENANT_ID%" ^
                      -out=tfplan
                '''
            }
        }

        stage('Manual Approval') {
            steps {
                input message: 'Approve Terraform Apply?', ok: 'Apply'
            }
        }

        stage('Terraform Apply') {
            steps {
                bat 'terraform apply -auto-approve tfplan'
            }
        }
    }

    post {
        success {
            echo '✅ Terraform deployment successful'
        }
        failure {
            echo '❌ Terraform pipeline failed'
        }
    }
}
