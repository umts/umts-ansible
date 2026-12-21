# frozen_string_literal: true

require 'pathname'
require 'yaml'

class VagrantConfig
  VALID_KEYS = %w[groups companions].freeze

  attr_reader :groups

  def self.load(root)
    root = Pathname(root)
    path = root.join('vagrant.local.yml')
    settings = path.exist? ? YAML.safe_load_file(path) : {}
    new(root, settings || {})
  end

  def initialize(root, settings)
    raise 'vagrant.local.yml must contain a mapping' unless settings.is_a?(Hash)

    @root = root
    @groups = settings.fetch('groups', ['umts_servers'])
    @companions = settings.fetch('companions', [])

    validate_config_keys!(settings)
    validate_groups!
    validate_companions!
  end

  def configure_companions(config)
    @companions.each do |name|
      path = @root.join('vagrant', 'companions', "#{name}.rb")
      raise "Unknown Vagrant companion: #{name} (expected #{path})" unless path.file?

      require path
      module_name = name.split('_').map(&:capitalize).join
      VagrantCompanions.const_get(module_name, false).configure(config)
    end
  end

  private

  def validate_companions!
    unless @companions.is_a?(Array) && @companions.all? do |name|
             name.is_a?(String) && name.match?(/\A[a-z][a-z0-9_]*\z/)
           end
      raise 'Vagrant companions must be a list of names made up of lowercase letters, numbers, or underscores'
    end
    return if @companions.uniq == @companions

    raise 'Vagrant companion names must be unique'
  end

  def validate_config_keys!(settings)
    extras = settings.keys - VALID_KEYS
    return if extras == []

    raise "Unknown Vagrant configuration values: #{extras.join(', ')}"
  end

  def validate_groups!
    return if @groups.is_a?(Array) && @groups.all? { |group| group.is_a?(String) && !group.empty? }

    raise 'Vagrant groups must be a list of non-empty strings'
  end
end
