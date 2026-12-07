# Maison Dorée — Dockerized & Kubernetes-Deployed Static Website

A luxury jewelry landing page from [TemplateMo](https://templatemo.com/tm-611-maison-doree) packaged as a production-ready **Nginx Alpine** Docker image and deployed to **Kubernetes** with **3 replicas**.

![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black)

**GitHub repository:** <https://github.com/abdoeladwy49-png/Maison-Doree>
**Docker Hub image:** <https://hub.docker.com/r/abdoeladwy49/maison-doree>

---

## 1. Project Overview

This project takes a static HTML/CSS/JavaScript website and delivers it the way a real production service would be shipped:

1. **Source of truth** lives in this GitHub repository (HTML, CSS, JS, images, Dockerfile, YAML).
2. **Docker** builds a self-contained image on top of `nginx:alpine`.
3. The image is **published to Docker Hub**.
4. **Kubernetes** pulls the published image and runs **3 replicas** of the site behind a single Service.

The result is a highly available, horizontally scaled website that can be rebuilt and redeployed from scratch with two commands.

---

## 2. Maison Dorée Website Description

**Maison Dorée** is an elegant single-page website for a fictional family-owned fine-gold jewelry atelier founded in 1987. The design uses a warm cream, ivory, and gold palette with a serif display typeface to convey luxury and heritage.

The page includes:

- **Sticky header** that gains a background on scroll, plus a full-screen mobile navigation menu.
- **Hero slideshow** that rotates three jewelry images every 4 seconds and updates the collection name and price.
- **Featured piece** section with materials, weight, chain length, and price.
- **Collections grid** (Bridal, Everyday Elegance, Statement, Heritage, Men's).
- **Brand story** and **craftsmanship** sections with statistics.
- **Client testimonials** with avatars.
- **Contact / appointment form** with client-side validation.
- **Footer** with contact details, links, and social placeholders.

> **Note:** the appointment form is a front-end demo. It shows a confirmation message and resets; no data is sent to a server. This keeps the project purely static.

---

## 3. Technologies Used

| Layer | Technology | Purpose |
|-------|------------|---------|
| Markup | HTML5 | Semantic single-page structure |
| Styling | CSS3 (custom properties, grid, flexbox, animations) | Responsive luxury design |
| Behavior | Vanilla JavaScript (ES6) | Header scroll effect, mobile nav, hero slideshow, form handling, scroll reveal |
| Web server | **Nginx (Alpine)** | Serves static assets with a tiny image footprint |
| Containerization | **Docker** | Reproducible image builds |
| Registry | **Docker Hub** | Image distribution |
| Orchestration | **Kubernetes** | 3-replica Deployment, Service, probes, resource limits |

---

## 4. Project Structure

```text
maison-doree/
├── index.html                       # The complete one-page website
├── templatemo-maison-style.css      # All styles (original template filename)
├── templatemo-maison-doree.js       # Nav, slideshow, scroll animations, form
├── images/                          # 13 jewelry / avatar / hero images
│   ├── maison-hero-01.jpg
│   ├── maison-hero-02.jpg
│   ├── maison-hero-03.jpg
│   ├── maison-doree-01.jpg … maison-doree-07.jpg
│   └── avatar-01.jpg … avatar-03.jpg
├── Dockerfile                       # Nginx Alpine image definition
├── .dockerignore                    # Keeps repo/deploy files out of the image
├── deployment.yaml                  # Kubernetes Deployment (3 replicas) + Service
├── README.md                        # This document
└── docs/
    └── screenshots/                 # Website screenshots used below
        ├── website-hero.jpg
        └── website-fullpage.jpg
```

The original template ships its CSS and JS at the repository root (not in `css/` and `js/` folders). To follow the assignment's instruction to **keep the template's original structure and filenames**, those names and locations were preserved exactly, so no asset path was broken.

---

## 5. Docker — Build and Run

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine) installed and running
- The repository cloned locally

### Build the image

```bash
docker build -t maison-doree:v1 .
```

### Run the container

```bash
docker run -d -p 8080:80 --name maison-doree maison-doree:v1
```

Open **http://localhost:8080** and verify:

- The full layout renders (header, hero, collections, story, testimonials, footer).
- All images load (no broken-image icons).
- The hero slideshow rotates and the title/price change.
- The header changes on scroll.
- The mobile menu works when the window is narrow.
- The browser console shows no errors.

### Useful container commands

```bash
docker ps                                  # confirm the container is running
docker logs maison-doree                   # Nginx access/error logs
docker inspect --format='{{.State.Health.Status}}' maison-doree
docker stop maison-doree && docker rm maison-doree
```

### How the image works

- Base image: `nginx:alpine` (small, fast, production-grade).
- Only the website files are copied to `/usr/share/nginx/html/`; the Dockerfile, YAML, README, and `.git` are never publicly served.
- Port `80` is exposed and Nginx runs in the foreground (`daemon off;`) so the container stays alive.
- A `HEALTHCHECK` requests `/` every 30 seconds.

---

## 6. Docker Hub

The image is published to Docker Hub under the `abdoeladwy49` account.

```bash
docker login

docker build -t abdoeladwy49/maison-doree:v1 .

docker push abdoeladwy49/maison-doree:v1
```

**Docker Hub image link:** <https://hub.docker.com/r/abdoeladwy49/maison-doree>

Optional versioning:

```bash
docker tag abdoeladwy49/maison-doree:v1 abdoeladwy49/maison-doree:latest
docker push abdoeladwy49/maison-doree:latest
```

If you rebuild after changing files, use a new tag (`v2`) or `--no-cache` to avoid a stale image:

```bash
docker build --no-cache -t abdoeladwy49/maison-doree:v2 .
```

---

## 7. Kubernetes Deployment

### Prerequisites

- A Kubernetes cluster: Docker Desktop (enable Kubernetes), Minikube, Kind, or a cloud cluster
- `kubectl` configured against that cluster
- The image pushed to Docker Hub (step 6)
- `deployment.yaml` already references the published image:

```yaml
image: abdoeladwy49/maison-doree:v1
```

### Apply

```bash
kubectl apply -f deployment.yaml
```

### Verify 3 replicas

```bash
kubectl get deployments
kubectl get pods -l app=maison-doree -o wide
kubectl get service maison-doree-service
```

Expected output — three Pods in `Running` status:

```text
NAME                                    READY   STATUS    RESTARTS   AGE
maison-doree-deployment-xxxxxxxxx-aaaaa 1/1     Running   0          30s
maison-doree-deployment-xxxxxxxxx-bbbbb 1/1     Running   0          30s
maison-doree-deployment-xxxxxxxxx-ccccc 1/1     Running   0          30s
```

### Access the website

**Docker Desktop / Minikube / any node with a reachable IP:**

```bash
# The Service is NodePort 30080
http://localhost:30080
```

> **Note:** Docker Desktop's built-in **kind** cluster does not publish NodePorts on the host. With that cluster, use the port-forward command below (verified at `http://localhost:8081`). On Minikube or a cloud cluster, the NodePort works directly.

**Port-forward (works on any cluster, including remote ones):**

```bash
kubectl port-forward service/maison-doree-service 8081:80
# then open http://localhost:8081
```

**Minikube shortcut:**

```bash
minikube service maison-doree-service
```

### How the Deployment is configured

| Setting | Value | Why |
|---------|-------|-----|
| `replicas` | `3` | Meets the 3-Pod requirement and survives a Pod failure |
| `strategy` | `RollingUpdate`, `maxUnavailable: 0` | No downtime during updates |
| `readinessProbe` | `GET /` | Traffic only reaches ready Pods |
| `livenessProbe` | `GET /` | Restarts a stuck container |
| `resources` | 50m/64Mi requests, 250m/128Mi limits | Predictable scheduling |
| `Service` | `NodePort` 30080 | Stable entry point to all 3 replicas |

### Scale, inspect, clean up

```bash
kubectl scale deployment maison-doree-deployment --replicas=5
kubectl describe deployment maison-doree-deployment
kubectl logs -l app=maison-doree --tail=20
kubectl delete -f deployment.yaml
```

---

## 8. Screenshots

### Homepage hero

![Maison Dorée homepage hero](docs/screenshots/website-hero.jpg)

### Full page

![Maison Dorée full page](docs/screenshots/website-fullpage.jpg)

### Kubernetes — 3 running Pods

![Three running Pods](docs/screenshots/kubectl-pods.png)

Verified locally on Docker Desktop's Kubernetes cluster: `3/3` replicas available, all Pods `Running`, and the site served through the Service on port 8081.

---

## 9. Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Cannot connect to the Docker daemon` | Docker Desktop is not running | Start Docker Desktop and wait for "Engine running" |
| Website loads but images are broken | Wrong build context | Run `docker build` from the project root that contains `index.html` and `images/` |
| Pods show `ErrImagePull` / `ImagePullBackOff` | Wrong username, image not pushed, or private repo | Check the image name, run `docker push`, or add an `imagePullSecrets` secret |
| Pods show `CrashLoopBackOff` | Nginx failed to start | `kubectl logs` and `kubectl describe pod` to inspect |
| `localhost:30080` not reachable | Cluster networking restrictions | Use `kubectl port-forward service/maison-doree-service 8081:80` |
| Old content after rebuild | Node cached the previous image / same `v1` tag | Use a new tag (`v2`), set `imagePullPolicy: Always`, and restart the rollout |
| Fonts look different offline | Google Fonts is external | Design falls back to Georgia/system fonts; internet is needed for the exact typography |

---

## 10. Assignment Requirements Checklist

- [x] **GitHub repository** with HTML, CSS, images, Dockerfile, and Kubernetes YAML
- [x] **Dockerfile** based on `nginx:alpine`, copying the site into `/usr/share/nginx/html`
- [x] **Docker build and local run** (`docker build -t maison-doree:v1 .`, `docker run -p 8080:80`)
- [x] **Full template works** — images, CSS, JavaScript, slideshow, responsive menu, form
- [x] **Docker Hub push** instructions and image link placeholder
- [x] **Kubernetes Deployment** with exactly `replicas: 3` and `containerPort: 80`
- [x] **`kubectl apply -f deployment.yaml`** plus verification commands
- [x] **Professional README** with overview, description, tech stack, structure, Docker, Hub, Kubernetes, and screenshots

---

## Credits

- Template: [Maison Dorée — TemplateMo 611](https://templatemo.com/tm-611-maison-doree)
- Photography: [Unsplash](https://unsplash.com)
- Template license: free to use, with the TemplateMo credit link retained in the footer.
