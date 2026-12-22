local function apply_overrides()
    vim.api.nvim_set_hl(0, "EndOfBuffer", { link = "NonText" })
    vim.api.nvim_set_hl(0, "Folded", { bg = "#313244" })
    for _, kind in ipairs({ "Error", "Hint", "Info", "Ok", "Warn" }) do
        vim.api.nvim_set_hl(0, "DiagnosticVirtualText" .. kind, { italic = true })
    end
end

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("UserColorOverrides", { clear = true }),
    callback = apply_overrides,
})

return {
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        config = function()
            require("catppuccin").setup({
                flavour = "mocha",
                transparent_background = true,
                term_colors = true,
                styles = {
                    comments = {},
                    conditionals = {},
                },
                integrations = {
                    cmp = true,
                    fidget = true,
                    mason = true,
                    native_lsp = {
                        enabled = true,
                    },
                    telescope = true,
                    treesitter = true,
                    which_key = false,
                },
            })
            vim.cmd.colorscheme("catppuccin")
        end,
    },
}
