return {
    {
        "stevearc/oil.nvim",
        ---@module "oil"
        ---@type oil.SetupOpts
        dependencies = { { "echasnovski/mini.icons", opts = {} } },
        opts = {
            view_options = {
                -- show hidden files
                show_hidden = true,
                -- show gitignored files
                is_git_ignored = function(name, buffr)
                    return false
                end
            }
        },
    }
}
