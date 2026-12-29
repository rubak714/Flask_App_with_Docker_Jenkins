# Does the Flask container actually answer?

[![CI](https://github.com/rubak714/Flask_App_with_Docker_Jenkins/actions/workflows/ci.yml/badge.svg)](https://github.com/rubak714/Flask_App_with_Docker_Jenkins/actions/workflows/ci.yml)

A Docker build can finish even when the app cannot start. This junior DevOps lab
asks a second question. Can a client reach both the home page and the health endpoint?

## How I would explain it to a 10-year-old

Imagine packing a toy that lights up. Closing the box tells you the toy fits.
You still need to press its button to see if it works. Docker packs the app,
and a small test opens the web page to check that it answers.

## Follow one build

1. Three [Flask tests](tests/test_app.py) check the greeting, the health response and a missing URL.
2. Docker runs the tests in a separate build stage and packages the app without the test files.
3. [The smoke check](scripts/check.sh) starts the image on an available loopback port and requests both routes.
4. The script removes only its own temporary container. An existing app on port 5000 stays untouched.

The [Jenkins pipeline](Jenkinsfile) and [GitHub Actions](.github/workflows/ci.yml) call the same script.
This version replaces the old automatic container replacement with temporary verification.
It publishes no image and makes no permanent deployment.

## Run it yourself

For a quick check with Python 3.13 in a virtual environment, run these from the project root.

```sh
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
```

For the container test, use a Linux machine with a local Docker Engine, a POSIX shell, curl and grep.

```sh
sh scripts/check.sh
```

To inspect the app manually, run these in one terminal and open
[the health page](http://127.0.0.1:5000/health). Press Ctrl+C when finished.

```sh
docker build --target runtime -t flask-lab .
docker run --rm -p 127.0.0.1:5000:5000 flask-lab
```

This example uses Flask's development server for a local lab.

## Run from Jenkins

The [companion setup lab](https://github.com/rubak714/Jenkins-Installation) covers the controller.
This build also needs a dedicated, trusted Linux agent labelled `docker-lab`
with Git and the local Docker tools above. Keep the controller separate.
Create a Pipeline job using **Pipeline script from SCM**, select Git,
use this repository's URL, select `*/main` and set the script path to `Jenkinsfile`.
Run only code you trust on an agent with Docker access.

## Evidence and troubleshooting

| What you see | What to check |
| --- | --- |
| Three unit tests pass | Flask responds in-process. The image still needs its own check. |
| Smoke check passed for /health and / | Both requests reached the running image. |
| Health check timed out | Check the image command and port 5000. Run the image manually to see errors. |
| Jenkins waits for an executor | Confirm that a trusted agent with the matching label is online. |

The CI badge links to run logs. GitHub Actions tests the shell script. A Jenkins console run still needs separate evidence.

## Proof and what is left

[GitHub Actions ran the container check](https://github.com/rubak714/Flask_App_with_Docker_Jenkins/actions/runs/52510538688).
It tested both routes on a temporary container. The next step is to run the same
script from Jenkins and save a cropped console result.

The [original Jenkinsfile](https://github.com/rubak714/Flask_App_with_Docker_Jenkins/blob/6427a60e22e5b7e16849b4ee0f4893f46c118020/Jenkinsfile)
shows the earlier local deployment exercise. It stopped a named container and
launched a replacement on port 5000. Read it for comparison. The current pipeline
keeps other containers running while checking the new image.

## Personal exercise for Rubaiya

On a practice branch, change the greeting and predict which check fails first.
Run the test, explain the failure, then restore the expected behaviour. Save your own red and green
results with the commit ID and a short explanation. Crop account details from screenshots.

## Project ownership

Rubaiya Kabir Pranti is the sole human project lead, responsible for decisions and analysis.
The original project credited GPT-4. The earlier [NYC Taxi Dashboard](https://github.com/rubak714/nyc-taxi-dashboard)
README, drafted with Claude, inspired the plain-language explanations and evidence sections here.
OpenAI Codex assisted with these lab changes, tests and documentation.
Automated checks and personal demonstrations are listed separately.
