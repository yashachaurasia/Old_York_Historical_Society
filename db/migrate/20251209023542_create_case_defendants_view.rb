class CreateCaseDefendantsView < ActiveRecord::Migration[7.1]
  def up
    execute <<-SQL.squish
      CREATE OR REPLACE VIEW case_defendants AS
      SELECT
        cc.case_id,
        cc.case_created_date,
        ca.accusation_code,
        a.description AS description,
        p.person_id,
        CONCAT(p.first_name, ' ', p.last_name) AS defendant_name
      FROM courtCase cc
      JOIN caseAccusation ca
        ON cc.case_id = ca.case_id
      INNER JOIN accusation a
        ON a.accusation_code = ca.accusation_code
      JOIN participation pa
        ON cc.case_id = pa.case_id
      JOIN person p
        ON pa.person_id = p.person_id
      WHERE pa.participant_type = 'DEFENDANT';
    SQL
  end

  def down
    execute "DROP VIEW IF EXISTS case_defendants"
  end
end