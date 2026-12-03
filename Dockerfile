FROM public.ecr.aws/lambda/python:3.12

# Patch OS RPMs, install tcsh, remove local-only Go RIE binary, and clean dnf cache
RUN dnf update -y \
    && dnf install -y tcsh \
    && dnf clean all \
    && rm -rf /var/cache/dnf /usr/local/bin/aws-lambda-rie

# Upgrade pip and install dependencies without caching duplicate wheels in /root/.cache/pip
COPY requirements.txt .
RUN pip3 install --no-cache-dir --upgrade pip \
    && pip3 install --no-cache-dir -r requirements.txt --target "${LAMBDA_TASK_ROOT}"

# Copy Lambda handler code (filtered by .dockerignore)
COPY . "${LAMBDA_TASK_ROOT}/"

LABEL version="0.2" \
      description="Containerized Generate: Download List Creator"

CMD [ "download_list_creator_lambda.event_handler" ]