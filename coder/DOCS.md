todo

main.tf    

resource "coder_agent" "main" {
  arch           = data.coder_provisioner.me.arch
  os             = "linux"
  startup_script = <<-EOT
    set -e
    sudo chown -R 1000:1000 ~/.local ~/.config || true
    if [ ! -f ~/.init_done ]; then
      cp -rT /etc/skel ~
      touch ~/.init_done
    fi



    sudo chown -R 1000:1000 ~/.local ~/.config || true


resource "docker_container" "workspace" {



      volumes {
    container_path = "/home/coder/.local/share/code-server/User"
    host_path      = "/config/shared-editor-settings"
    read_only      = false
  }