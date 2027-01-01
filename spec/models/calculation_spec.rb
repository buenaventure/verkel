# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Calculation do
  # Calculation.calculatables memoizes its result, including across examples.
  def reset_calculatables
    return unless described_class.instance_variable_defined?(:@calculatables)

    described_class.remove_instance_variable(:@calculatables)
  end

  before { reset_calculatables }
  after { reset_calculatables }

  describe '.calculatables' do
    it 'finds every class including Calculatable and creates its calculation', :aggregate_failures do
      expect(described_class.calculatables).to contain_exactly(GroupBoxIngredientUnitCache, ArticlePackingPlanner)
      expect(described_class.ids).to match_array(%w[GroupBoxIngredientUnitCache ArticlePackingPlanner])
    end

    # YARD::Handlers::Base, loaded in development, overrides .subclasses with
    # a list containing the class itself, which sends Object.descendants into an endless recursion.
    it 'copes with unrelated classes overriding .subclasses' do
      stub_const('Handler', Class.new { def self.subclasses = [self] })

      expect { described_class.calculatables }.not_to raise_error
    end
  end
end
