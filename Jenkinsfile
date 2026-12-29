pipeline {
    agent { label 'docker-lab' }
    options { timeout(time: 10, unit: 'MINUTES') }
    stages {
        stage('Build, test and verify the container') {
            steps {
                sh 'sh scripts/check.sh'
            }
        }
    }
}
