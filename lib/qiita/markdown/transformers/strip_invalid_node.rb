module Qiita
  module Markdown
    module Transformers
      # Wraps a node env to transform invalid node.
      class StripInvalidNode
        LIST_ITEM_NAMES = %w[li].freeze
        LIST_NAMES = %w[ol ul].freeze
        TABLE_PART_NAMES = %w[thead tbody tfoot tr td th].freeze
        TABLE_NAMES = %w[table].freeze

        def self.call(**args)
          # Skip other elements before allocating an instance; this runs for every node.
          return unless LIST_ITEM_NAMES.include?(args[:node_name]) || TABLE_PART_NAMES.include?(args[:node_name])

          new(**args).transform
        end

        def initialize(env)
          @env = env
        end

        def transform
          node.replace(node.children) if has_invalid_list_node? || has_invalid_table_node?
        end

        private

        def has_invalid_list_node?
          LIST_ITEM_NAMES.include?(name) && !has_ancestor?(LIST_NAMES)
        end

        def has_invalid_table_node?
          TABLE_PART_NAMES.include?(name) && !has_ancestor?(TABLE_NAMES)
        end

        # Walks up parents instead of Nokogiri::XML::Node#ancestors, which builds the whole ancestor list.
        def has_ancestor?(names)
          ancestor = node.parent
          while ancestor
            return true if names.include?(ancestor.name)

            ancestor = ancestor.parent
          end
          false
        end

        def name
          @env[:node_name]
        end

        def node
          @env[:node]
        end
      end
    end
  end
end
