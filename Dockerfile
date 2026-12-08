# System libraries needed by some R packages (fs needs libuv, V8 needs libnode,
# and ragg is built from source and needs the image libraries)
FROM rocker/tidyverse:4.4.1 AS sysdeps

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    libuv1-dev libnode-dev cmake \
    libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev libwebp-dev \
  && rm -rf /var/lib/apt/lists/*

# Stage 1: restore the R packages recorded in renv.lock
FROM sysdeps AS base

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project

RUN mkdir -p renv
COPY renv.lock renv.lock
COPY .Rprofile .Rprofile
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

RUN mkdir renv/.cache
ENV RENV_PATHS_CACHE=renv/.cache

RUN Rscript -e "renv::restore(prompt = FALSE)"

# Stage 2: copy the restored packages and add the project files
FROM sysdeps

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project
COPY --from=base /home/rstudio/project .

COPY Makefile .
COPY heart_disease_report.Rmd .

RUN mkdir code output raw_data report
COPY code code
COPY raw_data/processed.*.data raw_data/

# build the report, then move it to report/ (mounted from the host)
CMD ["sh", "-c", "make && mv heart_disease_report.html report"]
