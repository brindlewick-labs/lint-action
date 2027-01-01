# Small official base image from Docker Hub. Anonymous Docker Hub pulls are
# rate limited, so keep to one small image and pin its tag.
FROM python:3.14-alpine

RUN pip install --no-cache-dir yamllint==1.38.0

COPY entrypoint.sh /entrypoint.sh
# Files committed from Windows are not executable. Without the next line the
# container fails with "permission denied" (fault 2 in the fault version).
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
