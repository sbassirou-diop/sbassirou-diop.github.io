# Shared look of the figures of the extreme value course (hidden from the chapters)
ev <- list(ocean = "#0f2a43", river = "#0a5f93", rust = "#a8431f", green = "#2f855a",
           grey = "#b3bfc7", mute = "#51636f", line = "#e1e7ec")

theme_course <- function(base_size = 12, legend = "top") {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      text = ggplot2::element_text(colour = ev$ocean),
      axis.text = ggplot2::element_text(colour = ev$mute),
      axis.title = ggplot2::element_text(colour = ev$ocean, face = "bold", size = ggplot2::rel(.95)),
      panel.grid.major = ggplot2::element_line(colour = ev$line, linewidth = .4),
      panel.grid.minor = ggplot2::element_blank(),
      axis.line.x = ggplot2::element_line(colour = ev$mute, linewidth = .4),
      axis.ticks.x = ggplot2::element_line(colour = ev$mute, linewidth = .4),
      axis.ticks.length = grid::unit(3, "pt"),
      legend.position = legend, legend.title = ggplot2::element_blank(),
      plot.margin = ggplot2::margin(6, 10, 4, 4)
    )
}
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::theme_set(theme_course())
  ggplot2::update_geom_defaults("bar", list(fill = ev$river))
  ggplot2::update_geom_defaults("line", list(colour = ev$river))
}

# base R plots: light frame, horizontal labels, muted axes
knitr::knit_hooks$set(par = function(before, options) {
  if (before && isTRUE(options$par) && options$fig.show != "none")
    par(mar = c(3.6, 3.9, .8, .8), las = 1, bty = "l", mgp = c(2.4, .7, 0), tck = -.02,
        col.axis = ev$mute, col.lab = ev$ocean, fg = ev$mute, cex.axis = .85, cex.lab = .95)
})
knitr::opts_chunk$set(par = TRUE)
