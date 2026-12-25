# Command Cheat Sheet

Setup used in this repo: Docker Desktop Kubernetes (kind mode, context `docker-desktop`),
app namespace `dev`, ARC runners in `arc-systems` / `arc-runners`.

> Never put a token, password or key in a command line (it is saved in shell history).
> Let the tool prompt for it (`gh secret set NAME`, `aws configure`) or use `read -rs VAR`.

---

## Part 1 - Commands I have used

### Kubernetes - context and namespace
```bash
kubectl config get-contexts                               # list clusters; * = current, NAMESPACE column = default ns
kubectl config set-context --current --namespace=dev      # make dev the default namespace
kubectl config set-context --current --namespace=default  # switch back
kubectl get ns                                            # list namespaces
```

### Kubernetes - looking at the app
```bash
kubectl get pods                       # pods in the current namespace
kubectl get pods -n dev -o wide        # + pod IP and which node it runs on
kubectl get pods -A                    # every namespace
kubectl get pods -w                    # watch live, Ctrl+C to stop
kubectl get all -n dev                 # pods, services, deployments, replicasets
kubectl get svc                        # services
kubectl get sa -A                      # service accounts in all namespaces
kubectl get nodes -o wide
kubectl logs my-app-deployment-86487f868b-8jcfb   # app output of one pod
kubectl port-forward svc/my-app-svc 8080:80 -n dev  # open http://localhost:8080
```
Lesson: it is `kubectl logs`, not `kubectl log` (error: unknown command "log").

### Kubernetes - secrets and permissions (ARC setup)
```bash
read -rs GH_PAT                        # type/paste a value invisibly into a variable, then Enter
kubectl create secret generic gha-runner-pat -n arc-runners --from-literal=github_token="$GH_PAT"; unset GH_PAT
kubectl delete secret gha-runner-pat -n arc-runners
kubectl get secret -n arc-runners
kubectl apply -f arc/runner-rbac.yaml
kubectl auth can-i create deployments -n dev --as=system:serviceaccount:arc-runners:arc-deployer
```
Lesson: after `read -rs` the terminal looks frozen - it is waiting for input. Paste only the token
(Shift+Insert in Git Bash), nothing before it, then press Enter.
Lesson: `kubectl create` fails with "already exists" if the secret is there - delete it first.

### Helm / ARC
```bash
helm install arc --namespace arc-systems --create-namespace \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller
helm install arc-runner-set --namespace arc-runners -f arc/runner-set-values.yaml \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set
helm list -A
kubectl get pods -n arc-systems                       # controller + listener must be Running
kubectl get pods -n arc-runners                       # runner pods appear only while a job runs
kubectl get autoscalingrunnersets -n arc-runners      # PHASE should be Running
kubectl logs -n arc-systems deploy/arc-gha-rs-controller --tail=50
```
Lesson: 403 "Resource not accessible by personal access token" = token lacks permission
(fine-grained: Administration read/write; classic: `repo` scope). 401 "Bad credentials" = token wrong/regenerated.

### Git
```bash
git clone https://github.com/drey207henri/Learning-GitHub-Actions-hands-drey.git
git config --global user.name "drey207henri"
git config --global user.email "<id>+drey207henri@users.noreply.github.com"   # GitHub noreply email
git status
git switch main && git pull
git switch -c enable-app               # create a branch and switch to it
git switch deploy-using-kubectl        # also creates a local copy of a branch that exists on GitHub
git add . && git commit -m "message"
git push -u origin enable-app          # first push of a new branch
git fetch origin                       # refresh remote branches (no URL here!)
git branch                             # LOCAL branches only
git branch -a                          # local + remote branches
git rm <file>                          # delete a file and stage the deletion
```
Lesson: `git fetch origin https://...` fails with "invalid refspec" - `origin` already is the URL.
Lesson: a merged PR does not take new pushes - start a new branch from main for the next change.

### GitHub CLI
```bash
gh auth login
gh repo create
gh secret set DOCKERHUB_USERNAME       # prompts for the value
gh secret list
gh secret delete KUBECONFIG
gh variable list -e DEV
gh pr create
gh run list -L 5
gh run view <run-id> --log-failed
```

### AWS CLI
```bash
aws configure                          # enter keys at the prompts, never in chat or commands
aws configure set region us-east-1
aws configure set output json
aws sts get-caller-identity            # which account/user am I
```

### Terraform
```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output
```

### Python dependencies (hash-locked)
```bash
uv pip compile requirements.in -o requirements.txt --generate-hashes \
  --python-version 3.12 --python-platform x86_64-manylinux_2_28 --only-binary :all:
```

### Shell
```bash
clear
pwd
ls -la
```

---

## Part 2 - Other frequently used commands

### Kubernetes troubleshooting (in this order)
```bash
kubectl describe pod <pod>                    # Events at the bottom explain most failures
kubectl logs <pod> --previous                 # logs of the crashed previous container
kubectl logs -f deploy/my-app-deployment      # follow logs live
kubectl get events --sort-by=.lastTimestamp
kubectl exec -it <pod> -- sh                  # shell inside the container
```

### Kubernetes deploy and change
```bash
kubectl apply -f manifests/                   # apply every file in a folder
kubectl delete -f manifests/
kubectl rollout status  deploy/my-app-deployment
kubectl rollout history deploy/my-app-deployment
kubectl rollout undo    deploy/my-app-deployment   # roll back
kubectl rollout restart deploy/my-app-deployment
kubectl scale deploy/my-app-deployment --replicas=2
kubectl api-resources                         # every resource type and its short name
```
Rule: anything under `name:` must be lowercase letters, numbers and `-` (RFC 1123).

### Git
```bash
git log --oneline -5
git diff                     # unstaged changes
git diff --staged            # staged changes
git restore <file>           # discard local changes to a file (cannot be undone)
git branch -d <branch>       # delete a merged local branch
git stash / git stash pop    # park changes temporarily
```

### GitHub CLI
```bash
gh pr status
gh pr checks
gh run watch
gh run rerun <run-id> --failed
```

### Docker
```bash
docker ps                    # running containers
docker images
docker build -t my-app .
docker run -p 8000:8000 my-app
docker logs <container>
```

Help for any command: `kubectl <cmd> --help`, `gh <cmd> --help`, `git <cmd> --help`.
