
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'nwork1100/demo_ci'
        CONTAINER_NAME = 'demo-ci-dimension'
        DEPLOY_PORT = '8091'
    }
    
    stage('Test Failure Notification') {
   	 steps {
       	 error('Intentional failure test')
    	}
}    

    stages {
        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                        -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                        -t ${IMAGE_NAME}:latest .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_PASSWORD'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_PASSWORD" | docker login \
                            -u "$DOCKERHUB_USER" --password-stdin

                        docker push ${IMAGE_NAME}:${BUILD_NUMBER}
                        docker push ${IMAGE_NAME}:latest

                        docker logout
                    '''
                }
            }
        }

        stage('Deploy Container') {
            steps {
                sh '''
                    docker rm -f ${CONTAINER_NAME} 2>/dev/null || true

                    docker run -d \
                        --name ${CONTAINER_NAME} \
                        --restart unless-stopped \
                        -p ${DEPLOY_PORT}:80 \
                        ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }
    }

    post {
        always {
            script {
                
post {
    always {
        script {
            def message = currentBuild.currentResult == 'SUCCESS' ?
                "✅ Build completed: ${env.JOB_NAME} #${env.BUILD_NUMBER}" :
                "❌ Build failed: ${env.JOB_NAME} #${env.BUILD_NUMBER}"

            withCredentials([
                string(credentialsId: 'TELEGRAM_TOKEN', variable: 'TELEGRAM_TOKEN'),
                string(credentialsId: 'CHAT_ID', variable: 'CHAT_ID')
            ]) {
                withEnv(["TELEGRAM_MESSAGE=${message}"]) {
                    sh '''
                        curl --fail --silent --show-error \
                            --request POST \
                            "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
                            --data-urlencode "chat_id=${CHAT_ID}" \
                            --data-urlencode "text=${TELEGRAM_MESSAGE}"
                    '''
                }
            }
        }
    }
}

                    }
                }
            }
        }
    }
}

