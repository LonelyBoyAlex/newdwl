local function enable_transparency()
    vim.api.nvim_set_hl(0,"Normal",{bg="none"})
end
return {
    --[[    {
	"bitterhalt/neohellwal.nvim",
	name = "neohellwal",
	lazy = false,
	priority = 1000,
	opts = {},
	config = function()
	    vim.cmd([[colorscheme neohellwal)  put double square here
	end,
    },
    ]]
    { 
	"ellisonleao/gruvbox.nvim", 
	priority = 1000 , 
	config = function()
	    vim.cmd.colorscheme "gruvbox"
	    enable_transparency()
	end,
	opts = {}
    },
    {
	"nvim-lualine/lualine.nvim",
	 dependencies = {
	     "nvim-tree/nvim-web-devicons",
	 },
	 opts = {
	     theme = 'gruvbox',
	 }
    }
}
