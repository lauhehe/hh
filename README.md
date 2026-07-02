# in-school-project-
school cloud dev, app/web server

**Overview**
- **Purpose:** This repo contains helper scripts and a small Go template used for local development with symlinks/bind-mounts and a Minikube-friendly Docker image.

**Prerequisites**
- **Tools:** `bash`, `sudo` (for bind mounts), `go` (for the Go template), `docker`, `minikube`, and `kubectl`.

**Important Files**
- **connect script:** [connect_dir.sh](connect_dir.sh) — create or remove symlinks or bind-mounts between a SOURCE and DEST and save mappings.
- **Minikube image:** [Dockerfile.minikube](Dockerfile.minikube) — Dockerfile for images intended to run inside Minikube.
- **Minikube entrypoint:** [minikube-entrypoint.sh](minikube-entrypoint.sh) — helper entrypoint used by the Minikube image.
- **Go template:** [TEMPLATE/go/main.go](TEMPLATE/go/main.go) — small Go app used as an example service.

**Using the connect script**
- **Location:** `./connect_dir.sh`
- **Modes:** `link` (create/replace a symlink), `bind` (create a bind mount using sudo), `list`, `remove`.
- **DB file:** Saved mappings are appended to `.connect_paths` next to the script.

Examples:
```bash
# Create or update a symlink and save it as "myproj"
./connect_dir.sh -m link /home/user/project /opt/myproject -s myproj

# Bind-mount (requires sudo) and save as "datamap"
./connect_dir.sh -m bind /data/store /mnt/store -s datamap

# List saved mappings
./connect_dir.sh -m list

# Remove saved mapping named "myproj" (will attempt to unmount or remove link)
./connect_dir.sh -m remove -s myproj
```

**Build and run the Go example**
```bash
# From the repo root
cd TEMPLATE/go
go run main.go
# or build a binary
go build -o example-app main.go
./example-app
```

**Build Docker image for Minikube**
There are two common ways to build and use images with Minikube.

1) Use Minikube's Docker daemon (recommended while developing):
```bash
# Point your shell to Minikube's Docker daemon
eval "$(minikube docker-env)"
docker build -t hh/minikube:dev -f Dockerfile.minikube .
# The image is now available inside Minikube
```

2) Build locally and load into Minikube:
```bash
docker build -t hh/minikube:dev -f Dockerfile.minikube .
minikube image load hh/minikube:dev
```

You can then create a Pod/Deployment using this image (example):
```bash
kubectl run hh-example --image=hh/minikube:dev --port=8080
kubectl expose pod hh-example --type=NodePort --port=8080
kubectl get pods,svc
```

**Notes & Safety**
- **Bind mounts use `sudo`**: `-m bind` runs `mount --bind` and may require root privileges; be careful when mounting system directories.
- **Symlink replacement:** `ln -sfn` is used — DEST will be replaced without prompt.
- **DB file:** Removing a mapping tries to undo the action but may fail if the external state changed; check mounts and links manually if needed.

If you'd like, I can also:
- add inline comments to [connect_dir.sh](connect_dir.sh),
- add a small `kubectl` manifest for deploying the image, or
- create a simple Makefile to automate the build steps.
