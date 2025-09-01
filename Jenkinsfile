pipeline {
  agent any

  options {
    timestamps()
    buildDiscarder(logRotator(numToKeepStr: '15'))
    disableConcurrentBuilds()
  }

  parameters {
    choice(name: 'ENV', choices: ['dev', 'prod'], description: 'Environnement de déploiement')
    string(name: 'SITE_NAME', defaultValue: 'cars', description: 'Nom du site/dossier de déploiement')
    string(name: 'LINUX_DEPLOY_DIR', defaultValue: '/var/www', description: 'Racine web (Linux)')
    string(name: 'WIN_DEPLOY_DIR', defaultValue: 'C:\\inetpub\\wwwroot', description: 'Racine web (Windows IIS)')
  }

  environment {
    // Chemins calculés
    DEST_LINUX = "${LINUX_DEPLOY_DIR}/${params.SITE_NAME}"
    DEST_WIN   = "${WIN_DEPLOY_DIR}\\${params.SITE_NAME}"
  }

  stages {
    stage('Checkout') {
      steps {
        // Si GitHub public : remplace par l’URL de ton repo
        // git url: 'https://github.com/tonUser/site-vitrine-voitures.git', branch: 'main'
        checkout scm
      }
    }

    stage('Build') {
      steps {
        script {
          if (isUnix()) {
            sh 'bash ./build.sh'
          } else {
            bat 'build.bat'
          }
        }
      }
    }

    stage('Tests rapides') {
      steps {
        // “Tests” simples: vérifier que le HTML contient les sections attendues
        script {
          if (isUnix()) {
            sh "grep -q '<section id=\"catalogue\"' index.html"
          } else {
            bat 'findstr /C:"<section id=\\"catalogue\\"" index.html'
          }
        }
      }
    }

    stage('Archive') {
      steps {
        archiveArtifacts artifacts: 'site-vitrine.zip', fingerprint: true
      }
    }

    stage('Deploy') {
      when { anyOf { branch 'main'; branch 'master' } }
      steps {
        script {
          if (isUnix()) {
            sh """
              set -e
              sudo rm -rf "${DEST_LINUX}"
              sudo mkdir -p "${DEST_LINUX}"
              sudo unzip -o site-vitrine.zip -d "${DEST_LINUX}"
              sudo chown -R www-data:www-data "${DEST_LINUX}" || true
              echo "Déployé sur ${DEST_LINUX}"
            """
          } else {
            bat """
              if exist "%DEST_WIN%" rmdir /s /q "%DEST_WIN%"
              mkdir "%DEST_WIN%"
              powershell -Command "Expand-Archive -Path site-vitrine.zip -DestinationPath '%DEST_WIN%' -Force"
              echo Déployé sur %DEST_WIN%
            """
          }
        }
      }
    }
  }

  post {
    success {
      echo "✅ Build #${env.BUILD_NUMBER} OK — ENV=${params.ENV}"
    }
    failure {
      echo "❌ Build #${env.BUILD_NUMBER} FAILED"
    }
    always {
      cleanWs() // nettoie l’espace de travail
    }
  }
}
