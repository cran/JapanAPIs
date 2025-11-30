# JapanAPIs - Access Japanese Data via Public APIs and Curated Datasets
# Version 0.1.1
# Copyright (c) 2025 Renzo Caceres Rossi
# Licensed under the MIT License.
# See the LICENSE file in the root directory for full license text.

#' Get Japan's GDP (Current US$) from World Bank
#'
#' @description
#' Retrieves Japan's Gross Domestic Product (GDP) in current US dollars
#' for the years 2010 to 2022 using the World Bank Open Data API.
#' The indicator used is \code{NY.GDP.MKTP.CD}.
#'
#' @return A tibble with the following columns, or \code{NULL} if the API is unavailable:
#' \itemize{
#'   \item \code{indicator}: Indicator name (e.g., "GDP (current US$)")
#'   \item \code{country}: Country name ("Japan")
#'   \item \code{year}: Year of the data (integer)
#'   \item \code{value}: GDP value in numeric form
#'   \item \code{value_label}: Formatted GDP value (e.g., "1,466,464,899,304")
#' }
#'
#' @details
#' The function sends a GET request to the World Bank API.
#' If the API request fails or returns an error status code, the function returns \code{NULL} with an informative message.
#'
#' @note Requires internet connection. The data is retrieved in real time from the World Bank API.
#'
#' @source World Bank Open Data API: \url{https://data.worldbank.org/indicator/NY.GDP.MKTP.CD}
#'
#' @examples
#' \donttest{
#' # Requires internet connection
#' result <- get_japan_gdp()
#' if (!is.null(result)) {
#'   print(result)
#' }
#' }
#'
#' @seealso \code{\link[httr]{GET}}, \code{\link[jsonlite]{fromJSON}}, \code{\link[dplyr]{as_tibble}}, \code{\link[scales]{comma}}
#'
#' @importFrom httr GET content status_code timeout
#' @importFrom jsonlite fromJSON
#' @importFrom dplyr as_tibble mutate
#' @importFrom scales comma
#'
#' @export
get_japan_gdp <- function() {
  url <- "https://api.worldbank.org/v2/country/JPN/indicator/NY.GDP.MKTP.CD?format=json&date=2010:2022&per_page=100"

  # Wrap the entire API call in tryCatch for robust error handling
  tryCatch({
    res <- httr::GET(url, httr::timeout(10))

    if (httr::status_code(res) != 200) {
      status <- httr::status_code(res)
      message(sprintf("API request failed with status code %d. The World Bank API may be temporarily unavailable.", status))
      return(NULL)
    }

    content <- jsonlite::fromJSON(httr::content(res, "text", encoding = "UTF-8"))

    if (length(content) < 2 || is.null(content[[2]])) {
      message("No data returned from the World Bank API.")
      return(NULL)
    }

    data <- content[[2]]

    df <- dplyr::as_tibble(data.frame(
      indicator = data$indicator$value,
      country = data$country$value,
      year = as.integer(data$date),
      value = data$value,
      stringsAsFactors = FALSE
    )) |>
      dplyr::mutate(
        value_label = scales::comma(value, accuracy = 1)
      )

    return(df)

  }, error = function(e) {
    message(sprintf("Error accessing World Bank API: %s. Please check your internet connection or try again later.", conditionMessage(e)))
    return(NULL)
  })
}
