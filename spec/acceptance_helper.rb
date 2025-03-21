require "rails_helper"
require "rspec_api_documentation"
require "rspec_api_documentation/dsl"
require "rspec_api_documentation/writers/api_blueprint_writer"

RspecApiDocumentation.configure do |config|
  config.format = [:blueprint]
  config.request_body_formatter = :json
  config.request_headers_to_include = %w[Accept Authorization Content-Type]
  config.response_headers_to_include = %w[Content-Type]
  config.docs_dir = Rails.root.join("documentation", "api")

  config.response_body_formatter = proc do |response_content_type, response_body|
    if response_content_type.include?("application/json")
      result = JSON.parse(response_body, symbolize_names: true)
      if result.is_a? Array
        result = result.slice(0..1)
      elsif result[:data].is_a? Array
        result[:data] = result[:data].slice(0..1)
      end
      JSON.generate(result)
    else
      response_body
    end
  end
end

RspecApiDocumentation::Writers::BlueprintWriter = RspecApiDocumentation::Writers::ApiBlueprintWriter
