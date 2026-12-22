return {
    "folke/trouble.nvim",
    config = function()
        require("trouble").setup({})

        vim.keymap.set("n", "<leader>tt", function()
            require("trouble").toggle({ mode = "diagnostics" })
        end, { desc = "Diagnostics (Trouble)" })

        vim.keymap.set("n", "<leader>tT", function()
            require("trouble").toggle({ mode = "diagnostics", filter = { buf = 0 } })
        end, { desc = "Buffer diagnostics (Trouble)" })

        vim.keymap.set("n", "[t", function()
            require("trouble").prev({ skip_groups = true, jump = true })
        end, { desc = "Previous diagnostic" })

        vim.keymap.set("n", "]t", function()
            require("trouble").next({ skip_groups = true, jump = true })
        end, { desc = "Next diagnostic" })
    end,
}
