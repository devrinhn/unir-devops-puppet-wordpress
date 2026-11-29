Vagrant.configure("2") do |config|

  config.vm.box = "bento/ubuntu-24.04"
  config.vm.box_version = "202510.26.0"
  config.vm.box_architecture = "amd64"

  config.vm.hostname = "wordpress-server"

  config.vm.network "forwarded_port",
    guest: 80,
    host: 8080,
    host_ip: "127.0.0.1"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "UNIR-WordPress-Puppet"
    vb.memory = 4096
    vb.cpus = 1
    vb.gui = false
  end

  # Install Puppet
  config.vm.provision "shell", inline: <<-SHELL
    set -e

    if ! command -v puppet >/dev/null 2>&1; then
      apt-get update
      DEBIAN_FRONTEND=noninteractive apt-get install -y puppet-agent
    fi

    puppet --version
  SHELL

  # Execute Puppet manifests
  config.vm.provision "puppet" do |puppet|
    puppet.manifests_path = "manifests"
    puppet.manifest_file = "site.pp"
    puppet.module_path = "modules"
  end

end