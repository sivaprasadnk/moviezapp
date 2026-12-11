import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/model/crew.model.dart';
import 'package:moviezapp/model/images.model.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/related.video.model.dart';
import 'package:moviezapp/model/review.model.dart';
import 'package:moviezapp/model/social.media.model.dart';

class MovieCompleteDetailsModel {
  MovieDetails movie;
  List<Actor> actorsList;
  List<Crew> crewList;
  String overview;
  List<RelatedVideoModel> videoList;
  List<Movie> similarMoviesList;
  bool isFavourite;
  MovieWatchProvider? provider;
  MediaImagesModel images;
  List<ReviewModel> reviews;
  MovieCollectionDetails? collectionDetails;
  SocialMediaModel? socialMedia;

  MovieCompleteDetailsModel({
    required this.movie,
    required this.actorsList,
    required this.crewList,
    required this.overview,
    required this.videoList,
    required this.similarMoviesList,
    required this.isFavourite,
    this.provider,
    this.images = const MediaImagesModel(),
    this.reviews = const [],
    this.collectionDetails,
    this.socialMedia,
  });
}
