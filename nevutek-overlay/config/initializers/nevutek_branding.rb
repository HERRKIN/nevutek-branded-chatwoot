# frozen_string_literal: true

# NevuTek branding — additive overlay.
#
# Chatwoot seeds InstallationConfig from config/installation_config.yml on first
# install (ConfigLoader, reconcile_only_new: true). GlobalConfigService resolves
# values as DB > ENV > yml-default, so once the DB is seeded the yml defaults win
# unless the DB rows themselves are changed.
#
# Instead of editing installation_config.yml (which would conflict on upgrades),
# this initializer enforces the NevuTek branding values in the DB on every boot.
# No Chatwoot source file is modified.

NEVUTEK_BRANDING = {
  'INSTALLATION_NAME' => 'Nevutek',
  'BRAND_NAME' => 'Nevutek',
  'LOGO' => '/brand-assets/logo.png',
  'LOGO_DARK' => '/brand-assets/logo_dark.png',
  'LOGO_THUMBNAIL' => '/brand-assets/logo_thumbnail.png',
  'BRAND_URL' => 'https://nevutek.com',
  'WIDGET_BRAND_URL' => 'https://nevutek.com',
  'TERMS_URL' => 'https://nevutek.com',
  'PRIVACY_URL' => 'https://nevutek.com',
  'DISPLAY_MANIFEST' => false
}.freeze

Rails.application.config.after_initialize do
  # Guard: DB may be unavailable during asset precompile / before migrations.
  next unless ActiveRecord::Base.connection.table_exists?('installation_configs')

  changed = false
  NEVUTEK_BRANDING.each do |name, value|
    config = InstallationConfig.find_or_initialize_by(name: name)
    next if config.persisted? && config.value == value

    config.value = value
    config.save!
    changed = true
  end

  GlobalConfig.clear_cache if changed
rescue StandardError => e
  Rails.logger.warn("[NevuTek] branding init skipped: #{e.message}")
end
