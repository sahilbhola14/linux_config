import os
from shutil import which
from subprocess import call as subp_call

home = os.environ['HOME']

check_path = lambda path: os.path.exists(path)
call = lambda cmd: subp_call(cmd, shell=True) 


def install_editor(editor="nvim"):
    """Funciton installs the editor"""
    if which('nvim') is not None:
        print("Editor pre-installed")
    else:
        print("Installing NVIM (Stable) ....")
        call("sudo add-apt-repository ppa:neovim-ppa/stable")
        call("sudo apt update")
        call("sudo apt install -y neovim")

    path = home+"/.config/nvim"
    os.makedirs(path, exist_ok=True)
    os.makedirs(os.path.join(path, "undodir"), exist_ok=True)


def install_package_manager():
    """Function install packager manager"""
    print("Installing Vundle ...")
    path = home+"/.vim/bundle"
    if check_path(path) == False:
        call("git clone https://github.com/VundleVim/Vundle.vim.git "+os.path.join(path, "Vundle.vim"))


def create_links(local_file, target_file):
    """Function creates the links"""
    local_file = os.path.abspath(local_file)
    if os.path.exists(target_file):
        if os.path.islink(target_file):
            print('(X) Removing existing symbolic link ' + target_file)
            call('rm ' + target_file)
        else:
            print('Creating backup for ' + target_file)
            call('mv ' + target_file + ' ' + target_file + '.bak')
    print('(->) Creating symbolic link ' + target_file)
    call('ln -s ' + local_file + ' ' + target_file)


def install_packages():
    """Function install the packages"""
    call("nvim --cmd '' -c 'PluginInstall' -c 'qa!'")


def clean_packages():
    """Function clears the redundant packages"""
    call("nvim --cmd '' -c 'PluginClean' -c 'qa!'")


def configure_editor():
    # Install NVIM (stable)
    install_editor()

    # Install package manager
    install_package_manager()

    # Vim setup
    create_links(local_file="config/vim/vimrc", target_file=home+"/.vimrc")
    create_links(local_file="config/vim/plugins", target_file=home+"/.vim/.plugins")

    # Nvim setup
    create_links(local_file="config/nvim/colors", target_file=home+"/.config/nvim/colors")
    create_links(local_file="config/nvim/init.lua", target_file=home+"/.config/nvim/init.lua")
    create_links(local_file="config/nvim/lua", target_file=home+"/.config/nvim/lua")

    # Packages installation
    install_packages()

    # Clean unused packages
    clean_packages()
