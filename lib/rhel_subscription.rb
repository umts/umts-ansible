# frozen_string_literal: true

# This plugin configures the Red Hat Subscription Manager (RHSM) on the RHEL
# guest. It registers the system with RHSM using the provided credentials in
# the environment variables and installs the Insights client.
#
# The plugin also adds a trigger to unregister the system from RHSM before
# destroying the VM.
module RHELSubscription
  def self.configure(config)
    config.trigger.before :destroy do |trigger|
      trigger.name = 'unregister_rhsm'
      trigger.info = 'Unregistering the system from Red Hat Subscription Manager'

      trigger.on_error = :continue
      trigger.run_remote = { inline: <<~SHELL }
        sudo subscription-manager unregister
      SHELL
    end

    username, password = ENV.values_at('RHSM_USER', 'RHSM_PASSWORD').map(&:to_s)
    raise 'Set both RHSM_USER and RHSM_PASSWORD, or neither' if username.empty? != password.empty?

    unless username
      warn 'RHSM_USER and RHSM_PASSWORD are not set; skipping automatic RHEL registration. ' \
           'Package installation and updates may fail without another repository.'
      config.vm.provision 'shell', inline: 'sudo yum update -y'
      return
    end

    config.vm.provision 'shell', inline: <<~SHELL
      if ! sudo subscription-manager status; then
        sudo subscription-manager register \
             --username=#{username} \
             --password=#{password} \
             --name='vagrant-rhel9-#{username}'
        sudo yum install -y insights-client
        sudo insights-client --register
      fi
      sudo yum update -y
    SHELL
  end
end
