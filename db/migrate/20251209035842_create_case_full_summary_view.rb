class CreateCaseFullSummaryView < ActiveRecord::Migration[7.0]  # or 7.1 if your app uses that
  def up
    execute <<~SQL
      CREATE OR REPLACE VIEW case_full_summary AS
      SELECT 
          cc.case_id, 
          cc.case_created_date, 
          cc.court_fees, 
          c.name AS court_name, 
          a.description, 
          ca.evidence, 
          cda.defendants,                          
          v.name AS verdict_name, 
          p.description AS punishment_description, 
          j.fine_amount, 
          j.paid_to_complainant 
      FROM courtCase cc 
      JOIN court c 
          ON cc.court_id = c.court_id 
      JOIN caseAccusation ca 
          ON ca.case_id = cc.case_id 
      JOIN accusation a
          USING (accusation_code)
      LEFT JOIN case_defendants_agg cda 
          ON cda.case_id = cc.case_id 
         AND cda.description = a.description 
      LEFT JOIN judgement j 
          ON j.case_id = cc.case_id 
      LEFT JOIN verdict v 
          ON j.verdict_code = v.verdict_code 
      LEFT JOIN punishment p 
          ON j.punishment_code = p.punishment_code;
    SQL
  end

  def down
    execute <<~SQL
      DROP VIEW IF EXISTS case_full_summary;
    SQL
  end
end