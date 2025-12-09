class CreateCaseSummaryView < ActiveRecord::Migration[7.0]  # or [7.1] depending on your app
  def up
    execute <<~SQL
      CREATE OR REPLACE VIEW case_summary AS
      SELECT
          cc.case_id,
          a.description,
          v.name AS verdict_name,
          p.description AS punishment_description,
          j.fine_amount
      FROM courtCase cc
      LEFT JOIN judgement j
        ON cc.case_id = j.case_id
      LEFT JOIN verdict v
        ON j.verdict_code = v.verdict_code
      LEFT JOIN punishment p
        ON j.punishment_code = p.punishment_code
      LEFT JOIN caseAccusation ca
        ON cc.case_id = ca.case_id
      JOIN accusation a
        USING (accusation_code);
    SQL
  end

  def down
    execute <<~SQL
      DROP VIEW IF EXISTS case_summary;
    SQL
  end
end