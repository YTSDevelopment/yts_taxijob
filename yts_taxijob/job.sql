INSERT INTO `jobs` (`name`, `label`, `whitelisted`) VALUES
('taxi', 'Taxi', 0);

-- Insert job grades for the taxi job
INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) VALUES
('taxi', 0, 'recrue', 'Recruit', 200, '{}', '{}'),
('taxi', 1, 'novice', 'Novice Driver', 300, '{}', '{}'),
('taxi', 2, 'experimente', 'Experienced Driver', 400, '{}', '{}'),
('taxi', 3, 'uber', 'Uber Driver', 500, '{}', '{}'),
('taxi', 4, 'boss', 'Taxi Boss', 600, '{}', '{}');