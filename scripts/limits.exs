# Hard rules from the design: modules up to 300 lines, at most 5 direct dependencies.
max_lines = 300
max_deps = 5

long =
  for path <- Path.wildcard("{lib,test,scripts,config}/**/*.{ex,exs,heex}"),
      lines = path |> File.stream!() |> Enum.count(),
      lines > max_lines,
      do: "#{path}: #{lines} lines (max #{max_lines}). Split it by concept."

# Dev and test only dependencies do not ship, so they do not count.
shipped =
  Enum.reject(Mix.Project.config()[:deps], fn dep ->
    opts = dep |> Tuple.to_list() |> List.last()
    is_list(opts) and Keyword.has_key?(opts, :only)
  end)

extra =
  if length(shipped) > max_deps,
    do: ["#{length(shipped)} direct dependencies (max #{max_deps}). Remove one."],
    else: []

case long ++ extra do
  [] ->
    IO.puts("limits ok: #{length(shipped)}/#{max_deps} dependencies")

  errors ->
    Enum.each(errors, &IO.puts(:stderr, &1))
    System.halt(1)
end
