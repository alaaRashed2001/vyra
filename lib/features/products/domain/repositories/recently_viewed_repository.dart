abstract class RecentlyViewedRepository {
  Future<List<int>> getIds();

  Future<void> add(int productId);
}
