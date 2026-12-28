#!/bin/bash -x

# Production deploys run in GitHub Actions (.github/workflows/deploy.yml),
# which installs aws-sam-cli + poetry==1.7.1 and runs this script with CI=true.
# (The previous AWS CodeBuild/CodePipeline setup in buildspec.yml stopped
# building reliably; it is no longer used.)
# NOTE: the `poetry export` step below must run before `sam build` on the
# deploying machine: each lambda's pyproject depends on shared/ by path, so
# the exported requirements.txt contains a machine-local absolute file://
# reference to shared/. Regenerating it in CI makes that path point at the
# CI workspace, where shared/ actually exists.
# poetry >= 1.8 removed the built-in `export` command ("does not exist"),
# which is why poetry is pinned to 1.7.1 in CI.

poetry export -C menu_suggester -f requirements.txt --output menu_suggester/src/menu_suggester/requirements.txt --without-hashes
poetry export -C paprika_fetcher -f requirements.txt --output paprika_fetcher/src/paprika_fetcher/requirements.txt --without-hashes
poetry export -C shared -f requirements.txt --output shared/src/dinner_optimizer_shared/requirements.txt --without-hashes
poetry export -C upcoming_reminder -f requirements.txt --output upcoming_reminder/src/upcoming_reminder/requirements.txt --without-hashes
poetry export -C user_response_recorder -f requirements.txt --output user_response_recorder/src/user_response_recorder/requirements.txt --without-hashes

sam build --no-cached

if [ -z "$CI" ]; then
    sam deploy --guided
else
    sam deploy --capabilities CAPABILITY_IAM --no-fail-on-empty-changeset --no-confirm-changeset --no-progressbar
fi