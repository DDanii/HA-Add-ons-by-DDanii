# code-server settings sync



In main.tf in resource "coder_agent" "main" add to the startup_script:
```
    sudo chown -R 1000:1000 ~/.local || true
```
example:
```
resource "coder_agent" "main" {
  arch           = data.coder_provisioner.me.arch
  os             = "linux"
  startup_script = <<-EOT
    set -e
    sudo chown -R 1000:1000 ~/.local || true
    if [ ! -f ~/.init_done ]; then
      cp -rT /etc/skel ~
      touch ~/.init_done
    fi
```

and in resource "docker_container" "workspace" add these:

```
  volumes {
    container_path = "/home/coder/.local/share/code-server/User"
    host_path      = "/config/shared-editor-settings"
    read_only      = false
  }
    volumes {
    container_path = "/home/coder/.local/share/code-server/Machine"
    host_path      = "/config/shared-machine-settings"
    read_only      = false
  }
```