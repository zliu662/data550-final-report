heart_disease_report.html: heart_disease_report.Rmd code/04_render_report.R \
  output/heart_clean.rds output/table1.rds output/figure1.png
	Rscript code/04_render_report.R

output/heart_clean.rds: code/01_clean_data.R raw_data/processed.*.data
	Rscript code/01_clean_data.R

output/table1.rds: code/02_make_table1.R output/heart_clean.rds
	Rscript code/02_make_table1.R

# also creates output/prev_by_site.rds (used for inline text in the report)
output/figure1.png: code/03_make_figure1.R output/heart_clean.rds
	Rscript code/03_make_figure1.R

.PHONY: clean
clean:
	rm -f output/*.rds output/*.png heart_disease_report.html

# restore the R package environment recorded in renv.lock
.PHONY: install
install:
	Rscript -e "renv::restore(prompt = FALSE)"

# ---------------------------------------------------------------------------
# Docker
# ---------------------------------------------------------------------------
IMAGE = zliu662/data550-final

# build the Docker image locally (not needed to run the report: the image is
# also on DockerHub)
.PHONY: docker-build
docker-build:
	docker build --platform linux/amd64 -t $(IMAGE) .

# run the image (Mac/Linux); the compiled report is saved in report/
.PHONY: docker-run
docker-run:
	docker run --rm --platform linux/amd64 \
	  -v "$$(pwd)/report":/home/rstudio/project/report $(IMAGE)

# run the image (Windows, Git Bash); the extra / at the start of the path is
# needed for Git Bash to mount the folder correctly
.PHONY: docker-run-windows
docker-run-windows:
	docker run --rm --platform linux/amd64 \
	  -v "/$$(pwd)/report":/home/rstudio/project/report $(IMAGE)
