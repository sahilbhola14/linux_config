import os
from shutil import which
from subprocess import call as subp_call

home = os.environ['HOME']

check_path = lambda path: os.path.exists(path)
call = lambda cmd: subp_call(cmd, shell=True) 

def create_links(local_file, target_file):
    """Function creates the links"""
    local_file = os.path.abspath(local_file)
    if os.path.exists(target_file):
        if os.path.islink(target_file):
            print('Removing existing symbolic link ' + target_file)
            call('rm ' + target_file)
        else:
            print('Creating backup for ' + target_file)
            call('mv ' + target_file + ' ' + target_file + '.bak')
    print('Creating symbolic link ' + target_file)
    call('ln -s ' + local_file + ' ' + target_file)


def configure_inputrc():
    create_links(local_file="inputrc", target_file=home+"/.inputrc")
