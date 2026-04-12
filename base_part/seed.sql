COPY ml_lab.metric
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/metric.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.hyperparameter
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/hyperparameter.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.dataset
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/dataset.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.model
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/model.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.experiment
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/experiment.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.run
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/run.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.run_hyperparameter
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/run_hyperparameter.csv'
WITH (FORMAT csv, HEADER true);

COPY ml_lab.run_metric
FROM '/Users/egorzarubin/Documents/uni/2year/second_term/DB/project/zarubin-project/data/run_metric.csv'
WITH (FORMAT csv, HEADER true);

