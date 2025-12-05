import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/review_model.dart';

/// Repository for handling review operations with Supabase
class ReviewRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all reviews for an entity
  Future<List<ReviewModel>> getReviewsForEntity(String entityId) async {
    try {
      final response = await _client
          .from('reviews')
          .select('''
            *,
            profiles(full_name, avatar_url)
          ''')
          .eq('entity_id', entityId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  /// Get a user's review for a specific entity
  Future<ReviewModel?> getUserReviewForEntity({
    required String entityId,
    required String userId,
  }) async {
    try {
      final response = await _client
          .from('reviews')
          .select('''
            *,
            profiles(full_name, avatar_url)
          ''')
          .eq('entity_id', entityId)
          .eq('user_id', userId)
          .maybeSingle();

      if (response != null) {
        return ReviewModel.fromJson(response);
      }
      return null;
    } catch (e) {
      print('Error fetching user review: $e');
      return null;
    }
  }

  /// Create a new review
  Future<ReviewModel?> createReview({
    required String entityId,
    required String userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _client
          .from('reviews')
          .insert({
            'entity_id': entityId,
            'user_id': userId,
            'rating': rating,
            'comment': comment,
          })
          .select('''
            *,
            profiles(full_name, avatar_url)
          ''')
          .single();

      return ReviewModel.fromJson(response);
    } catch (e) {
      print('Error creating review: $e');
      rethrow;
    }
  }

  /// Update an existing review
  Future<ReviewModel?> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _client
          .from('reviews')
          .update({
            'rating': rating,
            'comment': comment,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', reviewId)
          .select('''
            *,
            profiles(full_name, avatar_url)
          ''')
          .single();

      return ReviewModel.fromJson(response);
    } catch (e) {
      print('Error updating review: $e');
      rethrow;
    }
  }

  /// Delete a review
  Future<bool> deleteReview(String reviewId) async {
    try {
      await _client.from('reviews').delete().eq('id', reviewId);
      return true;
    } catch (e) {
      print('Error deleting review: $e');
      return false;
    }
  }

  /// Get all reviews by a user
  Future<List<ReviewModel>> getReviewsByUser(String userId) async {
    try {
      final response = await _client
          .from('reviews')
          .select('''
            *,
            profiles(full_name, avatar_url),
            entities(name)
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching user reviews: $e');
      return [];
    }
  }

  /// Get average rating for an entity
  Future<double> getAverageRating(String entityId) async {
    try {
      final response = await _client
          .from('reviews')
          .select('rating')
          .eq('entity_id', entityId);

      if ((response as List).isEmpty) return 0.0;

      final total = response.fold<int>(
        0,
        (sum, review) => sum + (review['rating'] as int),
      );
      return total / response.length;
    } catch (e) {
      print('Error calculating average rating: $e');
      return 0.0;
    }
  }

  /// Get review count for an entity
  Future<int> getReviewCount(String entityId) async {
    try {
      final response = await _client
          .from('reviews')
          .select('id')
          .eq('entity_id', entityId);

      return (response as List).length;
    } catch (e) {
      print('Error getting review count: $e');
      return 0;
    }
  }

  /// Check if user has already reviewed an entity
  Future<bool> hasUserReviewed({
    required String entityId,
    required String userId,
  }) async {
    try {
      final response = await _client
          .from('reviews')
          .select('id')
          .eq('entity_id', entityId)
          .eq('user_id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error checking user review: $e');
      return false;
    }
  }
}
