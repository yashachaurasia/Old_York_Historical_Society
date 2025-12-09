class CreateCaseDefendantsAggView < ActiveRecord::Migration[7.1]
  def up
    execute <<-SQL
      CREATE OR REPLACE VIEW case_defendants_agg AS
      SELECT 
          cc.case_id,
          cc.case_created_date,
          a.description,
          GROUP_CONCAT(
              DISTINCT CONCAT(p.first_name, ' ', p.last_name)
              ORDER BY p.last_name, p.first_name
              SEPARATOR ', '
          ) AS defendants
      FROM courtCase cc
      JOIN caseAccusation ca
          ON ca.case_id = cc.case_id
      INNER JOIN accusation a
          USING (accusation_code)
      JOIN participation pa
          ON pa.case_id = cc.case_id
      JOIN person p
          ON p.person_id = pa.person_id
      WHERE pa.participant_type = 'DEFENDANT'
      GROUP BY 
          cc.case_id,
          cc.case_created_date,
          a.description;
    SQL
  end

  def down
    execute "DROP VIEW IF EXISTS case_defendants_agg"
  end
end