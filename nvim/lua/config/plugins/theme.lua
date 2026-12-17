-- theme
return {
    "rebelot/kanagawa.nvim",
    config = function()
        require("kanagawa").setup({
        })

        vim.cmd("colorscheme kanagawa-dragon")
        vim.cmd('hi! LineNr guibg=none ctermbg=none')

        -- remove telescope bg
        -- vim.cmd('hi! TelescopeBorder guibg=none ctermbg=none')
        -- vim.cmd('hi! TelescopeTitle guibg=none ctermbg=none')
    end
}
