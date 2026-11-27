FROM islasgeci/base:latest

RUN apt update && apt full-upgrade --yes && apt install --yes \
	curl \
	fd-find \
	npm \
	pip \
	ripgrep \
	universal-ctags \
	wget \
	&& \
	apt clean

RUN apt remove neovim --yes

# Instala modulos con pip
RUN pip install --upgrade pip && pip install \
	rope

# Instala paquetes de R
RUN Rscript -e "install.packages('languageserver', repos='http://cran.rstudio.com')"

# Install Neovim
RUN wget --directory-prefix="/root" https://github.com/neovim/neovim/releases/download/v0.12.0/nvim-linux-x86_64.appimage && \
	chmod u+x /root/nvim-linux-x86_64.appimage && \
	cd /root && /root/nvim-linux-x86_64.appimage --appimage-extract && \
	ln -s /root/squashfs-root/AppRun /usr/bin/nvim

WORKDIR /tmp/pde
COPY Makefile ./
RUN make install_tree_sitter

# Setup Neovim kickstart configuration
RUN mkdir --parents /root/.config && \
	git clone https://github.com/nvim-lua/kickstart.nvim.git /root/.config/nvim && \
	echo 'require("vimrc")' >> /root/.config/nvim/init.lua

# Download Copilot plugin
RUN git clone https://github.com/github/copilot.vim.git /root/.config/nvim/pack/github/start/copilot.vim


# Instala opencode
RUN apt install -y lsof
RUN curl -fsSL https://opencode.ai/install | bash
RUN export PATH=$PATH:$HOME/.opencode/bin
# Instala opencode.nvim
COPY opencode.lua /root/.config/nvim/lua/custom/plugins/
# Instala custom plugins
RUN sed -i "s/-- require 'custom.plugins'/require 'custom.plugins'/" /root/.config/nvim/init.lua

COPY dotfiles/. /root/
