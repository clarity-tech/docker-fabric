# Minimal fabfile used only by the CI smoke test (`fab -l`). It imports the same
# Fabric 1.x surface the real deploy fabfiles use, so a build that breaks those
# imports fails the pipeline before the image is published.
from fabric.api import local, env, run, cd, get, lcd, put  # noqa: F401
from fabric.decorators import task
from fabric.contrib.files import exists, upload_template  # noqa: F401


@task
def smoke():
    """No-op task; its presence proves fab can import and parse this fabfile."""
    print("docker-fabric image OK")
