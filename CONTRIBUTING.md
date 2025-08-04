# Contributing

## How to contribute

1. Fork the repository and create a feature branch from `master`.
2. Make your changes, keeping commits small and focused.
3. Run local validation before opening a pull request:

   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   helm lint k8s/helm/app
   helm template to-do-app k8s/helm/app --set ingress.enabled=true --set autoscaling.enabled=true
   ```

4. Ensure all checks pass.
5. Open a pull request describing your changes.

## Commit messages

Use clear, descriptive commit messages.
Prefer conventional commit prefixes such as:

- feat:
- fix:
- docs:
- ci:
- security:
- test:

## Pull requests

- Keep pull requests focused.
- Explain the problem and solution.
- Include relevant testing information.
- Update documentation when necessary.
