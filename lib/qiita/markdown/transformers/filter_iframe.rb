module Qiita
  module Markdown
    module Transformers
      class FilterIframe
        URL_WHITE_LIST = [].flatten.freeze

        HOST_WHITE_LIST = [
          Embed::Youtube::SCRIPT_HOSTS,
          Embed::SlideShare::SCRIPT_HOST,
          Embed::GoogleSlide::SCRIPT_HOST,
          Embed::Docswell::SCRIPT_HOSTS,
          Embed::Figma::SCRIPT_HOSTS,
          Embed::GoogleDrive::SCRIPT_HOST,
          Embed::StackBlitz::SCRIPT_HOST,
          Embed::BlueprintUe::SCRIPT_HOST,
          Embed::ClaudeArtifact::SCRIPT_HOST,
        ].flatten.freeze

        def self.call(**args)
          # Skip other elements before allocating an instance; this runs for every node.
          return unless args[:node_name] == "iframe"

          new(**args).transform
        end

        def initialize(env)
          @env = env
        end

        def transform
          if name == "iframe"
            if URL_WHITE_LIST.include?(node["src"]) || HOST_WHITE_LIST.include?(host_of(node["src"]))
              node["width"] = "100%"
              node.children.unlink
            else
              node.unlink
            end
          end
        end

        private

        def name
          @env[:node_name]
        end

        def node
          @env[:node]
        end

        def host_of(url)
          if url
            scheme = URI.parse(url).scheme
            Addressable::URI.parse(url).host if ["http", "https", nil].include? scheme
          end
        rescue Addressable::URI::InvalidURIError, URI::InvalidURIError
          nil
        end
      end
    end
  end
end
