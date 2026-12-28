# frozen_string_literal: true

# `process_spec.rb` covers the generated output for proto files that have a package.
RSpec.describe Twirp::ProtocPlugin::CodeGenerator do
  describe "#generate" do
    context "when the proto file has no package" do
      let(:proto_file) do
        Google::Protobuf::FileDescriptorProto.new(
          name: "greeter.proto",
          message_type: [
            Google::Protobuf::DescriptorProto.new(name: "HelloRequest"),
            Google::Protobuf::DescriptorProto.new(name: "HelloResponse")
          ],
          service: [
            Google::Protobuf::ServiceDescriptorProto.new(
              name: "Greeter",
              method: [
                Google::Protobuf::MethodDescriptorProto.new(
                  name: "SayHello",
                  input_type: ".HelloRequest",
                  output_type: ".HelloResponse"
                )
              ]
            )
          ]
        ).tap { |file| file.dependency_proto_files = [] }
      end

      it "generates a top-level service without a package" do
        output = described_class.new(proto_file, "greeter_pb", {generate: :service}).generate

        expect(output).to end_with(<<~RUBY)
          require_relative "greeter_pb"

          class GreeterService < ::Twirp::Service
            service "Greeter"
            rpc :SayHello, HelloRequest, HelloResponse, ruby_method: :say_hello
          end
        RUBY
      end

      it "generates a top-level standalone client without a package" do
        output = described_class.new(proto_file, "greeter_pb", {generate: :client}).generate

        expect(output).to end_with(<<~RUBY)
          require_relative "greeter_pb"

          class GreeterClient < ::Twirp::Client
            service "Greeter"
            rpc "SayHello", HelloRequest, HelloResponse, ruby_method: :say_hello
          end
        RUBY
      end
    end
  end
end
