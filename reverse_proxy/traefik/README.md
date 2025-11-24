
This configuration was inspired by this [blog post](https://svenvg.com/posts/traefik-essentials-reverse-proxy-with-docker-lets-encrypt/)


# I. PUBLIC DNS WITH LET'S ENCRYPT 

1. Setup the `.env` file
```
EMAIL=your@email.com 
BASE_DIR=../../data
DNS_HOST=1.1.1.1 # CLOUDFLARE
```

2. Create the needed folder with ACME json file
```bash
source .env
mkdir -p ${BASE_DIR}/traefik
touch ${BASE_DIR}/traefik/acme.json
chmod 600 ${BASE_DIR}/traefik/acme.json
```
3. Create network and start the docker

```bash 
docker network create traefik-network
docker compose -f reverse_proxy/traefik/Traefik-Lets-encrypt.yml up -d
```


# II. SELF-SIGNED CERTIFICATE

 1. Setup the `.env` file
```
EMAIL=your@email.com 
BASE_DIR=../../data
DNS_HOST=1.1.1.1 # CLOUDFLARE
```

2. Create the needed folder
```bash
source .env
mkdir -p ${BASE_DIR}/traefik/certs
mkdir -p ${BASE_DIR}/traefik/dynamic
```

3. Generate Certificat
```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout ${BASE_DIR}/traefik/certs/pocketid.key -out ${BASE_DIR}/traefik/certs/pocketid.crt -subj "/CN=id.anode.com"

openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout ${BASE_DIR}/traefik/certs/forgejo.key -out ${BASE_DIR}/traefik/certs/forgejo.crt -subj "/CN=git.anode.com"
̀```

4. Create Dynamic configuration 

```bash 
echo 'tls:' > ${BASE_DIR}/traefik/dynamic/tls.yml
echo '  certificates:' >> ${BASE_DIR}/traefik/dynamic/tls.yml
echo '    - certFile: "/certs/pocketid.crt"' >> ${BASE_DIR}/traefik/dynamic/tls.yml
echo '      keyFile: "/certs/pocketid.key"' >> ${BASE_DIR}/traefik/dynamic/tls.yml
``̀
5. Create network and start the docker

```bash 
docker network create traefik-network
docker compose -f reverse_proxy/traefik/Traefik-self-signed-certs.yml up -d
```



# III. UNSECURE CONFIG

 1. Setup the `.env` file
```
EMAIL=your@email.com 
BASE_DIR=../../data
DNS_HOST=1.1.1.1 # CLOUDFLARE
```
2. Create network and start the docker

```bash 
docker network create traefik-network
docker compose -f reverse_proxy/traefik/Traefik-Unsecured.yml
```