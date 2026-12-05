// lib/feature/market/domain/entity/coin_order.dart

/// Sort orders the BACKEND supports (market cap and volume only).
/// Converted to API text in MarketRemoteDataSourceImpl._orderParam.
/// Other sorts (price, 24h change) are done in the app: see CoinSort.
enum CoinOrder { marketCapDesc, marketCapAsc, volumeDesc, volumeAsc }