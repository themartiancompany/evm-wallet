# SPDX-License-Identifier: AGPL-3.0

#    -----------------------------------------------------
#    Copyright © 2024, 2025, 2026  Pellegrino Prevete
#
#    All rights reserved
#    -----------------------------------------------------
#
#    This program is free software: you can redistribute
#    it and/or modify it under the terms of the
#    GNU Affero General Public License as published by
#    the Free Software Foundation, either version 3 of
#    the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it
#    will be useful, but WITHOUT ANY WARRANTY;
#    without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#    See the GNU Affero General Public License for
#    more details.
#
#    You should have received a copy of the
#    GNU Affero General Public License
#    along with this program.
#    If not, see <https://www.gnu.org/licenses/>.

SHELL ?= bash
NPM ?= false
_NODE ?= true
_PROJECT=evm-wallet
_PROJECT_NPM=$(_PROJECT).js
_GHPAGES_CUSTOM_DOMAIN ?= true
_DOMAIN_ROOT ?= humaninstrumentalityproject.org
_DOMAIN ?= $(_PROJECT).$(_DOMAIN_ROOT)
_GITHUB_NS ?= themartiancompany
_GHPAGES_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)
_HTTP_URL ?= https://$(_DOMAIN)
HTML_GENERATOR ?= pandoc
PREFIX ?= /usr/local
DATA_DIR=$(DESTDIR)$(PREFIX)/share
DOC_DIR=$(DATA_DIR)/doc/$(_PROJECT)
BIN_DIR=$(DESTDIR)$(PREFIX)/bin
LIB_DIR=$(DESTDIR)$(PREFIX)/lib/$(_PROJECT)
MAN_DIR?=$(DATA_DIR)/man
BUILD_DIR=build
BUILD_HTML_DIR=build-html

DOC_FILES=\
  $(wildcard *.rst) \
  $(wildcard *.md)

RST_FILES=\
  $(wildcard \
      *.rst)
MD_FILES=\
  $(wildcard \
      *.md)

_BASH_FILES=\
  $(_PROJECT) \
  ether2wei \
  mkseed

_MAKE_EXE=\
  chmod \
    0755
_MAKE_LINK=\
  ln \
    -sv
_INSTALL_FILE=\
  install \
    -vDm644
_INSTALL_EXE=\
  install \
    -vDm755
_INSTALL_DIR=\
  install \
    -vdm755

_BUILD_TARGETS:=\
  html \
  man
_BUILD_TARGETS_ALL:=\
  all \
  $(_BUILD_TARGETS)
_CHECK_TARGETS=\
  shellcheck
_CHECK_TARGETS_ALL=\
  check \
  $(_CHECK_TARGETS)
_CLEAN_TARGETS_ALL:=\
  clean
_INSTALL_SCRIPTS_TARGETS=\
  install-bash-scripts \
  install-node-scripts \
  install-configs
_INSTALL_COMPLETION_TARGETS=\
  install-bash-completion \
  install-zsh-completion
_INSTALL_DOC_TARGETS=\
  install-doc \
  install-man
_INSTALL_TARGETS=\
  install-scripts \
  install-completion \
  $(_INSTALL_DOC_TARGETS)
_UNINSTALL_TARGETS_ALL=\
  uninstall-man \
  uninstall-scripts
_INSTALL_TARGETS_ALL=\
  install \
  $(_INSTALL_TARGETS) \
  $(_INSTALL_COMPLETION_TARGETS) \
  $(_INSTALL_SCRIPTS_TARGETS)
_PUBLISH_TARGETS:=\
  gh-pages \
  publish-gh-pages
_UNINSTALL_TARGETS:=\
  uninstall-man
_UNINSTALL_TARGETS_ALL:=\
  $(_UNINSTALL_TARGETS) \
  uninstall
_PHONY_TARGETS:=\
  $(_BUILD_TARGETS_ALL) \
  $(_CHECK_TARGETS_ALL) \
  $(_INSTALL_TARGETS_ALL) \
  $(_PUBLISH_TARGET_ALL) \
  $(_UNINSTALL_TARGETS_ALL)

all:

clean:

	rm \
	  -rf \
	  "$(BUILD_DIR)"
	make \
	  clean-html

clean-html:

	rm \
	  -rf \
	  "$(BUILD_HTML_DIR)"

prepare-man:

	git \
	  submodule \
	    update \
	    --init \
	      "man" || \
	true

build-man:

	make \
	  prepare-man
	cd \
	  "man"; \
	make
	mkdir \
	  -p \
	  "build/man"; \
	cp \
	  "man/variables.rst" \
	  "man/gas-transfer.1.rst" \
	  "man/block-number.1.rst" \
	  "man/$(_PROJECT).1.rst" \
	  "build/man"; \
	_tag="$$( \
	  git \
	    tag | \
	    sort \
	      -V | \
              head \
	        -n \
	          1)"; \
	sed \
	  "s/insert.version.here/$${_tag}/" \
	  -i \
	  "build/man/variables.rst"; \
	cat \
	  "man/$(_PROJECT).1.rst" | \
	  sed \
	    "s/$(_PROJECT_NPM)/$(_PROJECT)/g" > \
	    "build/man/$(_PROJECT_NPM).1.rst"; \
        for _file \
	  in "gas-transfer" \
	     "block-number" \
	     "$(_PROJECT_NPM)"; do \
	  rst2man \
	    "build/man/$${_file}.1.rst" \
	    "build/man/$${_file}.1"; \
	done; \
	rm \
	  "build/man/$(_PROJECT).1.rst" \
	  "build/man/$(_PROJECT_NPM).1.rst"; \
	rm \
	  "build/man/variables.rst"

build-npm:

	make \
	  build-man
	git \
	  submodule \
	    update \
	    --init \
	      "$(_PROJECT)/nodejs" || \
	true
	cd \
	  "$(_PROJECT)/nodejs"; \
	make \
	  build-npm

html:

	make \
	  prepare-man
	mkdir \
	  -p \
	  "$(BUILD_HTML_DIR)"
	sed \
	  "s/insert.version.here/$(_VERSION)/g" \
	  "variables.rst" > \
	  "$(BUILD_HTML_DIR)/variables.rst"; \
	_HTTP_URL="$(_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "true" ]]; then \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	fi; \
	sed \
	  "s|insert.domain.here|$${_HTTP_URL}|g" \
	  -i \
	  "$(BUILD_HTML_DIR)/variables.rst"; \
	cp \
	  -r \
	  "COPYING" \
	  $(MD_FILES) \
	  $(RST_FILES) \
	  *".html" \
	  *".tags" \
	  "$(BUILD_HTML_DIR)"; \
	cp \
	  "$${PWD}/man/dark-mode.css" \
	  "$(BUILD_HTML_DIR)/dark-mode.html"; \
	for _file in *"tags.html"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$(BUILD_HTML_DIR)/$${_file}"; \
	done; \
	make \
	  build-html-md-$(HTML_GENERATOR); \
	make \
	  build-html-rst-$(HTML_GENERATOR); \
	cp \
	  "$(BUILD_HTML_DIR)/README.html" \
	  "$(BUILD_HTML_DIR)/index.html"; \
	rm \
	  -vf \
	  "$${PWD}/$(BUILD_HTML_DIR)/dark-mode.html" \
	  "$${PWD}/$(BUILD_HTML_DIR)/"*.md \
	  "$${PWD}/$(BUILD_HTML_DIR)/"*.rst;

build-html-md-pandoc:

	cd \
	  "$(BUILD_HTML_DIR)"; \
	for _file in $(MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  cat \
	    "$${PWD}/$${_file%.md}.tags" \
	    "$${PWD}/$${_file}" > \
	    "$${PWD}/$${_file%.md}.web.md"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file%.md}.web.md" \
	    -H \
	      "$${PWD}/$${_file%.md}.tags.html" \
	    -H \
	      "$${PWD}/dark-mode.html" \
	    -V \
	      title:"" \
	    -o \
	      "$${PWD}/$${_file%.md}.html"; \
	done

build-html-rst-pandoc:

	cd \
	  "$(BUILD_HTML_DIR)"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file}" \
	    -H \
	      "$${PWD}/$${_file%.rst}.tags.html" \
	    -H \
	      "$${PWD}/dark-mode.html" \
	    -o \
	      "$${PWD}/$${_file%.rst}.html"; \
	done

gh-pages:

	git \
	  clone \
	    "https://github.com/$(_GITHUB_NS)/$(_PROJECT)" \
	    --branch \
	      "gh-pages" \
	    "$(BUILD_HMTL_DIR)" || \
	git \
	  init \
	    "$(BUILD_HTML_DIR)" \
	    --initial-branch \
	      "gh-pages" || \
	true; \
	git \
	  -C \
	    "$(BUILD_HTML_DIR)" \
	  remote \
	    add \
	      "origin-$(_GITHUB_NS)" \
	      "github:$(_GITHUB_NS)/$(_PROJECT)" || \
	true; \
	git \
	  -C \
	    "$(BUILD_HTML_DIR)" \
	  pull \
	    "origin-$(_GITHUB_NS)" \
	      "gh-pages" || \
	true; \
	make \
	  html; \
	cd \
	  "$(BUILD_HTML_DIR)"; \
	git \
	  add \
	    "COPYING" \
	    *".html"; \
	git \
 	  commit \
	    -a \
	    -S \
	    -m \
	    "Build HTML pages."


check: shellcheck

shellcheck:

	cd \
	  "$(_PROJECT)/bash"; \
	shellcheck \
	  -s \
	    "bash" \
	  $(_BASH_FILES)

install: $(_INSTALL_TARGETS)

install-scripts:

	make \
	  install-bash-scripts
	if [[ "$(_NODE)" == "true" ]]; then \
	  make \
	    install-node-scripts; \
	fi

install-completion: $(_INSTALL_COMPLETION_TARGETS)

install-bash-scripts:

	for _file in $(_BASH_FILES); do \
	  $(_INSTALL_EXE) \
	    "$(_PROJECT)/bash/$${_file}" \
	    "$(BIN_DIR)/$${_file}"; \
	done

install-node-scripts:

	_node_submodule="$$( \
          ls \
	    "$(_PROJECT)/nodejs")"; \
	if [[ "$${_node_submodule}" == "" ]]; then \
	  git \
	    submodule \
	      update \
	      --init \
	        "$(_PROJECT)/nodejs"; \
	fi
	if [[ "$(_NPM)" == "false" ]]; then \
	  $(_INSTALL_DIR) \
	    "$(LIB_DIR)/nodejs"; \
	  cp \
	    -r \
	    $$(printf \
	         "$${PWD}/$(_PROJECT)/nodejs/%s " \
	         $$(cat \
	              "$(_PROJECT)/nodejs/package.json" | \
	              jq \
	                --raw-output \
	                '.files[]')) \
	    "$(LIB_DIR)/nodejs"; \
	  for _file in "$(_PROJECT)/nodejs/lib/"*; do \
	    _name="$$( \
	      basename \
	        "$${_file}")"; \
	    rm \
	      "$(LIB_DIR)/$${_name}"; \
	    ln \
	      -s \
	      "$(PREFIX)/lib/$(_PROJECT)/nodejs/lib/$${_name}" \
	      "$(LIB_DIR)/$${_name}" || \
	      true; \
	  done; \
	  if [[ ! -d "$(DESTDIR)$(PREFIX)/lib/node_modules/$(_PROJECT_NPM)" ]]; then \
	    ln \
	      -s \
	      "$(PREFIX)/lib/$(_PROJECT)/nodejs" \
	      "$(DESTDIR)$(PREFIX)/lib/node_modules/$(_PROJECT_NPM)"; \
	  fi; \
	elif [[ "$(_NPM)" == "true" ]]; then \
	  make \
	    install-npm; \
	  ln \
	   -s \
	   "$(PREFIX)/lib/node_modules/$(_PROJECT_NPM)" \
	   "$(LIB_DIR)/nodejs"; \
	fi

install-npm:

	git \
	  submodule \
	    update \
	    --init \
	      "$(_PROJECT)/nodejs" || \
	true
	cd \
	  "$(_PROJECT)/nodejs"; \
	make \
	  install-npm

install-bash-completion:

	$(_INSTALL_FILE) \
	  "completion/bash_completion" \
          "$(DATA_DIR)/bash-completion/completions/$(_PROJECT)"

install-zsh-completion:

	$(_INSTALL_FILE) \
	  "completion/zsh_completion" \
          "$(DATA_DIR)/zsh/site-functions/_$(_PROJECT)"

install-configs:

	$(_INSTALL_DIR) \
	  "$(LIB_DIR)/configs"
	$(_INSTALL_FILE) \
	  "configs/IERC20."* \
	  "$(LIB_DIR)/configs"

install-doc:

	$(_INSTALL_FILE) \
	  $(DOC_FILES) \
	  -t \
	  "$(DOC_DIR)/"

install-man:

	install \
	  -vdm755 \
	  "$(MAN_DIR)/man1"
	rst2man \
	  "man/ether2wei.1.rst" \
	  "$(MAN_DIR)/man1/ether2wei.1"
	rst2man \
	  "man/$(_PROJECT).1.rst" \
	  "$(MAN_DIR)/man1/$(_PROJECT).1"
	rst2man \
	  "man/mkseed.1.rst" \
	  "$(MAN_DIR)/man1/mkseed.1"

publish: publish-gh-pages

publish-gh-pages:

	make \
	  "gh-pages"; \
	cd \
	  "$(BUILD_HTML_DIR)"; \
	git \
	  push \
	    "origin-$(_GITHUB_NS)" \
	    "gh-pages";

uninstall-scripts:

	if [[ "$(_NODE)" == "true" ]]; then \
	  cd \
	    "$(_PROJECT)/nodejs"; \
	  make \
	    "uninstall-scripts"; \
	fi
	for _file in $(_BASH_FILES); do \
	  rm \
	    -vrf \
	    "$(BIN_DIR)/$${_file}"; \
	done


.PHONY: $(_PHONY_TARGETS)
