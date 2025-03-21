require "rails_helper"
RSpec.describe NotificationEventWorker do
  describe "#perform" do
    let(:sqs_msg) { double("sqs_msg") }
    let(:event) { { "event_id" => "event_id_123" } }

    it "processes the event" do
      expect(subject).to receive(:process_event).with(JSON.parse(event.to_json))

      subject.perform(sqs_msg, event.to_json)
    end
  end

  describe "#process_event" do
    let(:params) { { "event_id" => "event_id_123", "event_data" => {} } }
    let(:result) { double("result") }

    context "when ProcessSqsEventService succeeds" do
      before do
        allow(ProcessSqsEventService).to receive(:process).and_return(result)
        allow(result).to receive(:success?).and_return(true)
      end

      it "logs the success status" do
        expect(subject).to receive(:log_success).with(params["event_id"])

        subject.send(:process_event, params)
      end
    end

    context "when ProcessSqsEventService fails" do
      let(:failure) { double("failure") }

      before do
        allow(ProcessSqsEventService).to receive(:process).and_return(result)
        allow(result).to receive_messages(success?: false, failure: failure)
      end

      it "logs the failure status" do
        expect(subject).to receive(:log_failure).with(params["event_id"], failure)

        subject.send(:process_event, params)
      end
    end
  end
end
