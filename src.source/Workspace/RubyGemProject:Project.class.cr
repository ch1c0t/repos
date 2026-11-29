def self.detect?(path : Path) : Bool
  File.exists?(path / "Gemfile") &&
    Dir.glob((path / "*.gemspec").to_s).size == 1
end

def build : Bool
  puts "💎 Identified as a Ruby gem project using Bundler and RubyGems"

  puts "🛠️  Running bundle install..."
  unless run_cmd("bundle", ["install"])
    puts "❌ 'bundle install' failed"
    return false
  end

  gemspecs = Dir.glob((@path / "*.gemspec").to_s)
  unless gemspec = gemspecs.first?
    puts "❌ No gemspec found"
    return false
  end

  install_dir = ruby_install_directory
  bin_dir = executable_directory
  Dir.mkdir_p(bin_dir)

  gem_file = install_dir / "#{@name}.gem"

  puts "🛠️  Building the local gem..."
  unless run_cmd("gem", ["build", gemspec, "--output", gem_file.to_s])
    puts "❌ 'gem build' failed"
    return false
  end

  puts "🛠️  Installing the local gem for the current user..."
  if run_cmd("gem", [
       "install",
       "--user-install",
       "--no-document",
       "--force",
       "--bindir",
       bin_dir.to_s,
       gem_file.to_s,
     ])
    puts "✅ Ruby gem installation successful"
    true
  else
    puts "❌ 'gem install' failed"
    false
  end
end

private def ruby_install_directory : Path
  Path.home / ".cache" / "repos" / @path.to_s.gsub("/", "_")
end

private def executable_directory : Path
  ruby_install_directory / "bin"
end
