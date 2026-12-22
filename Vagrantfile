# -*- mode: ruby -*-
# vi: set ft=ruby :
# frozen_string_literal: true

require_relative 'lib/ssh_config'
require_relative 'lib/rhel_subscription'
require_relative 'lib/vagrant_config'

settings = VagrantConfig.load(__dir__)

Vagrant.configure('2') do |config|
  config.vm.define 'main', default: true do |web|
    web.vm.network 'private_network', ip: '10.19.69.10'
    web.vm.box = 'generic/rhel9'

    SSHConfig.configure(web)
    RHELSubscription.configure(web)

    web.vm.provision 'ansible' do |ansible|
      ansible.compatibility_mode = '2.0'
      ansible.playbook = 'main.yml'
      ansible.galaxy_role_file = 'requirements.yml'
      ansible.groups = settings.groups.to_h { |group| [group, ['main']] }
      ansible.extra_vars = {
        running_in_vagrant: true
      }
    end
  end

  settings.configure_companions(config)
end
