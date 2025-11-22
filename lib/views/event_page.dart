// lib/views/events_screen.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import 'package:shivathuli/models/event_model.dart';
import 'package:shivathuli/services/api_service.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  // ✅ Re-introducing the state variables needed for pagination.
  final ApiService apiService = ApiService();
  final ScrollController _scrollController = ScrollController();
  List<Event> events = [];
  bool isLoading = true;
  bool isFetchingMore = false;
  String? nextCursor;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // ✅ Re-introducing the scroll listener to trigger loading more events.
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!isFetchingMore && hasMore) {
        _loadMoreEvents();
      }
    }
  }

  // Fetches the first page of events.
  Future<void> _fetchEvents() async {
    setState(() => isLoading = true);
    try {
      final result = await apiService.fetchEvents(perPage: 10);
      if (mounted) {
        setState(() {
          events = result['events'];
          nextCursor = result['nextCursor'];
          hasMore = nextCursor != null;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Failed to load events: $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Fetches subsequent pages of events.
  Future<void> _loadMoreEvents() async {
    if (nextCursor == null) return;
    setState(() => isFetchingMore = true);
    try {
      final result = await apiService.fetchEvents(
        perPage: 10,
        cursor: nextCursor,
      );
      if (mounted) {
        setState(() {
          events.addAll(result['events']);
          nextCursor = result['nextCursor'];
          hasMore = nextCursor != null;
        });
      }
    } catch (e) {
      print("Error loading more events: $e");
    } finally {
      if (mounted) {
        setState(() => isFetchingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (events.isEmpty) {
      return _buildEmptyState();
    }
    return _buildEventsList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/json/ShivaGod.json',
            width: 250,
            height: 250,
          ),
          const SizedBox(height: 24),
          const Text(
            'No events found.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ✅ The ListView is now updated to handle the pagination loading indicator.
  Widget _buildEventsList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(8.0),
      // The item count now includes an extra item for the loading indicator if needed.
      itemCount: events.length + (isFetchingMore ? 1 : 0),
      itemBuilder: (context, index) {
        // If this is the last item and we are fetching more, show a spinner.
        if (index == events.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return _buildEventCard(events[index]);
      },
    );
  }

  Widget _buildEventCard(Event event) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (event.imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: event.imageUrl,
              placeholder: (context, url) => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 12),
                Text(
                  'Date: ${event.startDate.toLocal().toString().split(' ')[0]}',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}