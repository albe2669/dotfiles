{
  category = "Programming languages";
  name = "clojure";

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      clojure
      leiningen
    ];
  };
}
