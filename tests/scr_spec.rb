#!/usr/bin/env rspec

require_relative "test_helper"

require "yast"
require "tempfile"

module Yast
  describe SCR do
    shared_examples "path_first_arg" do |method|
      describe ".#{method}" do
        # additional arguments for method
        let(:args) do
          arity = Yast::SCR.method(method).arity
          next [] if arity < 2
          Array.new(arity - 1, "test")
        end

        it "raises exception if first is not String or Yast::Path" do
          expect { Yast::SCR.public_send(method, 1, *args) }.to raise_error(ArgumentError)
        end

        it "passed path arguments with method name prepended to underlayer wrapper" do
          etc_path = Yast::Path.new(".etc")
          expect(Yast::SCR).to receive(:call_builtin_wrapper).with(method.to_s, etc_path, *args)
          Yast::SCR.public_send(method, etc_path, *args)
        end

        it "convert passed string as first argument to path" do
          etc_path = Yast::Path.new(".etc")
          expect(Yast::SCR).to receive(:call_builtin_wrapper).with(method.to_s, etc_path, *args)
          Yast::SCR.public_send(method, ".etc", *args)
        end
      end
    end

    include_examples "path_first_arg", :Read
    include_examples "path_first_arg", :Write
    include_examples "path_first_arg", :Execute
    include_examples "path_first_arg", :Dir
    include_examples "path_first_arg", :Error
    include_examples "path_first_arg", :RegisterAgent
    include_examples "path_first_arg", :UnregisterAgent
    include_examples "path_first_arg", :UnmountAgent

    # SCR is implemented in builtinx.so while the methods of the returned objects are in yastx.so
    context "when an agent returns a wrapped YCP object" do
      around do |example|
        Tempfile.create("scr_spec") do |file|
          file.write(content)
          file.close
          @path = file.path
          example.run
        end
      end

      context "and it is a YCode" do
        let(:content) { "{ return $[ \"a\" : 1 + 1 ]; }" }

        it "can be called" do
          code = Yast::SCR.Read(Yast::Path.new(".target.ycp"), @path)
          expect(code).to be_a(Yast::YCode)
          expect(code.call).to eq("a" => 2)
        end
      end

      context "and it is a Byteblock" do
        let(:content) { "\x01\x02" }

        it "can be converted to a string" do
          block = Yast::SCR.Read(Yast::Path.new(".target.byte"), @path)
          expect(block).to be_a(Yast::Byteblock)
          expect(block.to_s).to include("0102")
        end

        it "can be passed back to an agent" do
          block = Yast::SCR.Read(Yast::Path.new(".target.byte"), @path)
          File.write(@path, "")
          expect(Yast::SCR.Write(Yast::Path.new(".target.byte"), @path, block)).to eq(true)
          expect(File.read(@path)).to eq(content)
        end
      end
    end
  end
end
