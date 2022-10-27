#File installs all the configurations
import os 
from shutil import which
from subprocess import call as subp_call
from editor_config import configure_editor
from inputrc_config import configure_inputrc

#Configure editor
configure_editor()

#Configure xresources
def copy_xresources():
    xresources = os.path.expanduser("~/.Xresources")
    home_path = os.path.expanduser("~")
    if os.path.isfile(xresources):
        print("Xresources already exists")
        return
    print("Installing Xresources")
    os.system("cp -r config/Xresources {}".format(home_path))

copy_xresources()
#Configure input rc
#configure_inputrc()


