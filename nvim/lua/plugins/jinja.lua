-- Comfortable editing of Jinja templates like `prometheus.yml.j2`.
--
-- HiPhish/jinja.vim uses Vim's *compound filetype* mechanism: for a file
-- named `foo.yml.j2` it strips the `.j2`, detects the base type (`yaml`) and
-- sets filetype to `yaml.jinja`. Vim then loads BOTH syntax files, so the
-- YAML structure and the `{{ ... }}` / `{% ... %}` Jinja constructs are
-- highlighted together. Pure vimscript syntax plugin: no treesitter parser
-- required, nothing to configure.
--
-- Loads at startup (defaults.lazy = false) so its ftdetect autocmd is
-- registered before any buffer is read.
return {
  { "HiPhish/jinja.vim" },
}
