# frozen_string_literal: true

module VagrantCompanions
  module Db
    def self.configure(config)
      config.vm.define 'db' do |db|
        db.vm.network 'private_network', ip: '10.19.69.20'
        db.vm.box = 'bento/ubuntu-24.04'
        db.vm.provision 'shell', inline: script
      end
    end

    def self.script
      <<~SH
        #!/bin/sh
        apt-get update
        apt-get install -y mariadb-server
        mysql <<-'SQL'
          CREATE DATABASE IF NOT EXISTS application_production;
          CREATE USER IF NOT EXISTS 'my_application'@'10.19.69.10' IDENTIFIED BY 'PASSWORD';
          GRANT ALL PRIVILEGES ON application_production.* TO 'my_application'@'10.19.69.10';
        SQL
        cat <<-'EOF' > /etc/mysql/mariadb.conf.d/99-vagrant.cnf
          [mysqld]
          bind-address = 10.19.69.20
        EOF
        systemctl restart mariadb
      SH
    end
  end
end
