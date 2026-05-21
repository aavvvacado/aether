// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/nervous_system/domain/entities/chat_message.dart';
import 'features/nervous_system/presentation/blocs/boss_timer/boss_timer_bloc.dart';
import 'features/nervous_system/presentation/blocs/boss_timer/boss_timer_event.dart';
import 'features/nervous_system/presentation/blocs/boss_timer/boss_timer_state.dart';
import 'features/nervous_system/presentation/blocs/chat/chat_bloc.dart';
import 'features/nervous_system/presentation/blocs/chat/chat_event.dart';
import 'features/nervous_system/presentation/blocs/chat/chat_state.dart';
import 'features/nervous_system/presentation/blocs/raid/raid_bloc.dart';
import 'features/nervous_system/presentation/blocs/raid/raid_event.dart';
import 'features/nervous_system/presentation/blocs/raid/raid_state.dart';
import 'raid_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create and seed a local FakeFirebaseFirestore to run perfectly standalone
  final FakeFirebaseFirestore fakeFirestore = FakeFirebaseFirestore();
  
  await fakeFirestore.collection('events').doc('dragon_raid').set(<String, dynamic>{
    'slots_filled': 0,
    'max_slots': 15,
  });

  // Seed default chat messages
  final CollectionReference<Map<String, dynamic>> chatCollection = fakeFirestore.collection('chats');
  final DateTime now = DateTime.now();
  
  await chatCollection.add(<String, dynamic>{
    'sender': 'System',
    'text': '🛡️ World Event: Dragon Raid is now open! Geo-location locking active.',
    'timestamp': now.subtract(const Duration(minutes: 5)),
  });
  await chatCollection.add(<String, dynamic>{
    'sender': 'ShadowSlayer',
    'text': 'Looking for an epic raid group! Ready to tank the boss.',
    'timestamp': now.subtract(const Duration(minutes: 3)),
  });
  await chatCollection.add(<String, dynamic>{
    'sender': 'ElvenMage',
    'text': 'Casting Blizzard! Let\'s defeat Aurelia the Dreaded!',
    'timestamp': now.subtract(const Duration(minutes: 1)),
  });

  final RaidService raidService = RaidService(firestore: fakeFirestore);

  runApp(MyApp(
    firestore: fakeFirestore,
    raidService: raidService,
  ));
}

class MyApp extends StatelessWidget {
  final FirebaseFirestore firestore;
  final RaidService raidService;

  const MyApp({
    super.key,
    required this.firestore,
    required this.raidService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<BossTimerBloc>(
          create: (BuildContext context) => BossTimerBloc()..add(const StartBossTimer()),
        ),
        BlocProvider<RaidBloc>(
          create: (BuildContext context) => RaidBloc(
            raidService: raidService,
            firestore: firestore,
          )..add(const LoadRaidStatus()),
        ),
        BlocProvider<ChatBloc>(
          create: (BuildContext context) => ChatBloc(
            firestore: firestore,
          )..add(const LoadChatMessages()),
        ),
      ],
      child: MaterialApp(
        title: 'Project Aether: Nervous System',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF08080C),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00F2FE),
            secondary: Color(0xFFFF8C00),
            surface: Color(0xFF14141E),
          ),
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF060608),
              Color(0xFF0D0D15),
              Color(0xFF07070B),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'PROJECT AETHER',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3.0,
                              color: Color(0xFF00F2FE),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'NERVOUS SYSTEM DASHBOARD',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: Colors.white.withOpacity(0.95),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00F2FE).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF00F2FE).withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.wifi, color: Color(0xFF00F2FE), size: 14),
                          SizedBox(width: 6),
                          Text(
                            'LIVE PROTOCOL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              color: Color(0xFF00F2FE),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // World Boss Timer Panel (The Global Pulse)
                const BossTimerPanel(),
                const SizedBox(height: 20),

                // Main split layout (Geo-Raid and Chat)
                Expanded(
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      if (constraints.maxWidth > 800) {
                        // Desktop Row Layout
                        return const Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(flex: 5, child: GeoRaidPanel()),
                            SizedBox(width: 20),
                            Expanded(flex: 6, child: ChatPanel()),
                          ],
                        );
                      } else {
                        // Mobile Column Layout
                        return const Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(flex: 5, child: GeoRaidPanel()),
                            SizedBox(height: 20),
                            Expanded(flex: 6, child: ChatPanel()),
                          ],
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BossTimerPanel extends StatelessWidget {
  const BossTimerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // @AETHER: Using RepaintBoundary around the high-frequency 100ms BossTimer ticks to
    // prevent full-screen canvas rebuilds, maintaining 60fps rendering efficiency.
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: const Color(0xFF141424).withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: BlocBuilder<BossTimerBloc, BossTimerState>(
          builder: (BuildContext context, BossTimerState state) {
            final double hp = state.hpPercentage;
            final Color hpColor = hp > 0.5
                ? const Color(0xFF00FF87)
                : hp > 0.25
                    ? const Color(0xFFFFB300)
                    : const Color(0xFFFF3B30);

            return Row(
              children: <Widget>[
                // Holographic Arc Icon
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: hp,
                        strokeWidth: 4.5,
                        backgroundColor: Colors.white.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(hpColor),
                      ),
                    ),
                    const Icon(
                      Icons.flash_on,
                      color: Color(0xFF00F2FE),
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(width: 20),

                // Time Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'WORLD BOSS: AURELIA THE DREADED',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${(hp * 100).toStringAsFixed(1)}% HP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: hpColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // HP Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: hp,
                          minHeight: 8,
                          backgroundColor: Colors.white.withOpacity(0.05),
                          valueColor: AlwaysStoppedAnimation<Color>(hpColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Expanded(
                            child: Text(
                              'DECISION TIMELINE:',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            state.formattedTime,
                            style: const TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00F2FE),
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class GeoRaidPanel extends StatelessWidget {
  const GeoRaidPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // @AETHER: Using localized BlocBuilder to isolate rebuilds of the Geo-Raid card
    // so user interaction doesn't redraw the timer or chat widgets.
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFF141424).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: BlocBuilder<RaidBloc, RaidState>(
        builder: (BuildContext context, RaidState state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Section Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Expanded(
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.shield, color: Color(0xFFFF8C00), size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'GEO-RAID REGISTRY',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${state.slotsFilled}/${state.maxSlots} SLOTS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: state.slotsFilled >= state.maxSlots
                          ? const Color(0xFFFF3B30)
                          : const Color(0xFFFF8C00),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Visual Slot Registry
              Expanded(
                child: Center(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: state.maxSlots,
                    itemBuilder: (BuildContext context, int index) {
                      final bool isOccupied = index < state.slotsFilled;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: isOccupied
                              ? const Color(0xFFFF8C00).withOpacity(0.2)
                              : Colors.white.withOpacity(0.02),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isOccupied
                                ? const Color(0xFFFF8C00).withOpacity(0.8)
                                : Colors.white.withOpacity(0.1),
                            width: 1.5,
                          ),
                          boxShadow: isOccupied
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: const Color(0xFFFF8C00).withOpacity(0.2),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Icon(
                            isOccupied ? Icons.verified_user : Icons.radio_button_unchecked,
                            color: isOccupied
                                ? const Color(0xFFFF8C00)
                                : Colors.white.withOpacity(0.2),
                            size: 18,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),

              if (state.errorMessage != null) ...<Widget>[
                Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFF3B30),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // SignUp Action Button
              ElevatedButton(
                onPressed: state.isJoining || state.hasJoined || state.slotsFilled >= state.maxSlots
                    ? null
                    : () {
                        // Generate a mock unique User ID for client
                        final String clientUserId = 'warrior_${DateTime.now().millisecondsSinceEpoch % 10000}';
                        context.read<RaidBloc>().add(JoinRaidRequested(userId: clientUserId));
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C00),
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.white.withOpacity(0.06),
                  disabledForegroundColor: Colors.white.withOpacity(0.3),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 5,
                ),
                child: state.isJoining
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        state.hasJoined
                            ? 'RAID REGISTRATION CONFIRMED'
                            : state.slotsFilled >= state.maxSlots
                                ? 'RAID IS FULL'
                                : 'INITIALIZE ATOMIC JOIN',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key});

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFF141424).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header
          const Row(
            children: <Widget>[
              Icon(Icons.forum, color: Color(0xFF00F2FE), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ENGAGEMENT BROADCAST',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Message Feed
          Expanded(
            child: BlocConsumer<ChatBloc, ChatState>(
              listener: (BuildContext context, ChatState state) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
              },
              builder: (BuildContext context, ChatState state) {
                if (state.messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No broadcast signals.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: state.messages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ChatMessage msg = state.messages[index];
                    final bool isSystem = msg.sender == 'System';
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSystem
                                ? const Color(0xFF00F2FE).withOpacity(0.05)
                                : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSystem
                                  ? const Color(0xFF00F2FE).withOpacity(0.2)
                                  : Colors.white.withOpacity(0.05),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      msg.sender,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSystem
                                            ? const Color(0xFF00F2FE)
                                            : const Color(0xFFFF8C00),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.3),
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 12.5,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Message Input Field
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Transmit signal...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.4),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF00F2FE), width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) {
                    final String val = _controller.text.trim();
                    if (val.isNotEmpty) {
                      context.read<ChatBloc>().add(
                            SendChatMessage(sender: 'UserNode', text: val),
                          );
                      _controller.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF00F2FE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF00F2FE).withOpacity(0.5),
                  ),
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF00F2FE), size: 18),
                  onPressed: () {
                    final String val = _controller.text.trim();
                    if (val.isNotEmpty) {
                      context.read<ChatBloc>().add(
                            SendChatMessage(sender: 'UserNode', text: val),
                          );
                      _controller.clear();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
