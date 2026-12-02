# No docker but podman is installed (e.g. Bazzite, Fedora): same CLI, so pass it through
if ! command -v docker >/dev/null && command -v podman >/dev/null; then
  docker () {
    podman "$@"
  }
fi

# docker-machine is the old macOS setup; only define its helpers where it exists
if command -v docker-machine >/dev/null; then
docker-create () {
  docker-machine create --driver virtualbox $1
  eval $(docker-machine env $1)
  docker ps -a
}

docker-start () {
  docker-machine start $1
  eval $(docker-machine env $1)
  docker ps -a
}
fi

docker-status () {
  if command -v docker-machine >/dev/null; then
    docker-machine ls
  fi
  docker images
  docker ps -a
}

docker-clear () {
  docker stop $(docker ps -a -q)
  docker rm $(docker ps -a -q)
  docker rmi $(docker images -q)
  docker ps -a
  docker images
}

docker-remove () {
  docker stop $(docker ps -a -q)
  docker rm $(docker ps -a -q)
  docker ps -a
}

docker-open () {
  docker exec -it $1 bash
}
