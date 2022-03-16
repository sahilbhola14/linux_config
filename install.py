#File installs all the configurations
import os 
from shutil import which
from subprocess import call as subp_call
from editor_config import configure_editor
from inputrc_config import configure_inputrc

#Configure editor
configure_editor()

#Configure input rc
#configure_inputrc()


