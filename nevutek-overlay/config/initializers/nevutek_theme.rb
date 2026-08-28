# frozen_string_literal: true

# NevuTek theme injector — additive overlay.
#
# On every HTML response this middleware:
#   1. Injects the NevuTek stylesheet <link> into <head> (black theme), with a
#      cache-busting ?v=<mtime> so a changed CSS is picked up without a hard
#      refresh and without stale caches in production.
#   2. Applies a few SAFE, literal brand-text replacements for the pages that
#      hardcode "Chatwoot" outside the main app (super-admin console + install
#      onboarding), which INSTALLATION_NAME does not cover.
#
# No Chatwoot source file (layout, view, SCSS) is edited.

module Nevutek
  class ThemeInjector
    CSS_PATH = Rails.root.join('public/nevutek-theme.css')

    # Literal, high-specificity replacements. Deliberately NOT a blind
    # "Chatwoot" -> "Nevutek" gsub: the frontend uses `window.Chatwoot`, so a
    # global replace would break JS. Only unambiguous visible-text fragments.
    TEXT_REPLACEMENTS = {
      'SuperAdmin | Chatwoot' => 'SuperAdmin | Nevutek',
      'Welcome to Chatwoot' => 'Welcome to Nevutek',
      'alt="Chatwoot"' => 'alt="Nevutek"'
    }.freeze

    def initialize(app)
      @app = app
    end

    def call(env)
      status, headers, response = @app.call(env)
      return [status, headers, response] unless html_response?(headers)

      body = +''
      response.each { |part| body << part }
      response.close if response.respond_to?(:close)

      body = inject_stylesheet(body)
      TEXT_REPLACEMENTS.each { |from, to| body = body.gsub(from, to) }

      headers['Content-Length'] = body.bytesize.to_s
      [status, headers, [body]]
    end

    private

    def inject_stylesheet(body)
      return body unless body.include?('</head>')
      return body if body.include?('nevutek-theme.css')

      tag = %(<link rel="stylesheet" href="/nevutek-theme.css?v=#{css_version}">)
      body.sub('</head>', "#{tag}</head>")
    end

    def css_version
      File.mtime(CSS_PATH).to_i
    rescue StandardError
      1
    end

    def html_response?(headers)
      content_type = headers['Content-Type'] || headers['content-type']
      content_type&.include?('text/html')
    end
  end
end

Rails.application.config.middleware.use Nevutek::ThemeInjector
