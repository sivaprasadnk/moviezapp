import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/crew.model.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/related.video.model.dart';
import 'package:moviezapp/model/tv.show.details.dart';

class TvShowCompleteDetailsModel {
  TvShowDetails tvShow;
  List<Actor> actorsList;
  List<Crew> crewList;
  String overview;
  List<RelatedVideoModel> videoList;
  List<TvShowDetails> similarTvShowsList;
  bool isFavourite;
  MovieWatchProvider? provider;
  TvShowCompleteDetailsModel({
    required this.tvShow,
    required this.actorsList,
    required this.crewList,
    required this.overview,
    required this.videoList,
    required this.similarTvShowsList,
    required this.isFavourite,
    this.provider,
  });
}
