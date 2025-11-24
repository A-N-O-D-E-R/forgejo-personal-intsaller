
This is an implementation of this [blog post](https://nickcunningh.am/blog/how-to-setup-and-configure-forgejo-with-support-for-forgejo-actions-and-more)

# Prerequisites
- Docker v21
- Docker Compose v21




## TODO : STEP (TO IMPL AUTO INSTALL): 

## DNS setup
### public DNS
```bash
# create ACME json file
mkdir -p ./data 
touch ./data/acme.json
chmod 600 ./data/acme.json
```


### local docker stack  (self-certif)
```bash
#create network


# setup pocketId .env
echo "APP_URL=https://id.anode.com" > oauth2/.env
echo "TRUST_PROXY=true" >> oauth2/.env
echo "MAXMIND_LICENSE_KEY=  " >> oauth2/.env
echo "PUID=1000 " >> oauth2/.env
echo "PGID=1000" >> oauth2/.env
# 
docker compose -f oauth2/PocketID.yml  up -d 
```

now you need to add "id.anode.com" in your dns or your hosts like `echo "127.0.0.1 id.anode.com" >> /etc/hosts`


## SETUP POCKET ID :
Got to https://id.anode.com/signup/setup




