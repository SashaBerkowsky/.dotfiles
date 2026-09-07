return {
    "tpope/vim-fugitive",
    cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gblame", "Gclog" },
    keys = {
        { "<leader>gs", "<cmd>Git<cr>", desc = "Git status" },
        { "<leader>gdf", "<cmd>Gvdiffsplit<cr>", desc = "Diff current file (vertical)" },
        { "<leader>gDf", "<cmd>Gvdiffsplit main<cr>", desc = "Diff current file vs main" },
        { "<leader>gb", "<cmd>Git blame<cr>", desc = "Git blame" },
        { "<leader>gl", "<cmd>0Gclog<cr>", desc = "File commit history" },
    },
}
