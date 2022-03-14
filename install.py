#File installs all the configurations
import os 
from shutil import which
from subprocess import call as subp_call
from editor_config import configure_editor


#Configure editor
configure_editor()


