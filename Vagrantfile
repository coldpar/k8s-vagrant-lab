NUM_WORKERS = 2
CONTROL_IP  = "192.168.56.10"

Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-22.04"

  # Control plane
  config.vm.define "control" do |node|
    node.vm.hostname = "control"
    node.vm.network "private_network", ip: CONTROL_IP
    node.vm.provider "virtualbox" do |vb|
      vb.memory = 2048
      vb.cpus   = 2
    end
    node.vm.provision "shell", path: "scripts/common.sh"
    node.vm.provision "shell", path: "scripts/control.sh"
  end

  # Worker nodes
  (1..NUM_WORKERS).each do |i|
    config.vm.define "worker#{i}" do |node|
      node.vm.hostname = "worker#{i}"
      node.vm.network "private_network", ip: "192.168.56.#{10 + i}"
      node.vm.provider "virtualbox" do |vb|
        vb.memory = 2048
        vb.cpus   = 2
      end
      node.vm.provision "shell", path: "scripts/common.sh"
      node.vm.provision "shell", path: "scripts/worker.sh"
    end
  end
end