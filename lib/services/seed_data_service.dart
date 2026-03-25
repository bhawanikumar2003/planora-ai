import 'package:uuid/uuid.dart';

import '../models/booking.dart';
import '../models/notification_item.dart';
import '../models/organizer_profile.dart';
import '../models/review_item.dart';

class SeedDataService {
  SeedDataService() : _uuid = const Uuid();

  final Uuid _uuid;

  List<OrganizerProfile> organizers() {
    return const [
      OrganizerProfile(
        id: 'org-001',
        ownerUserId: 'own-venue-01',
        businessName: 'Royal Shaadi Planners',
        ownerName: 'Aman Verma',
        phone: '9123456780',
        email: 'royalshaadi@planora.app',
        state: 'Uttar Pradesh',
        district: 'Lucknow',
        address: 'Gomti Nagar Extension, Lucknow',
        categories: ['Wedding', 'Decoration', 'Catering'],
        about:
            'Luxury wedding planning, stage decor, catering setup, entry design, bridal room styling, and full day coordination.',
        services: [
          ServicePackage(
            id: 'svc-001',
            title: 'Premium Wedding Setup',
            fullPrice: 175000,
            advancePrice: 35000,
            description:
                'Complete wedding decor, stage, lighting, seating, and coordination.',
            inclusions: [
              'Stage decor',
              'Tent setup',
              'Lighting',
              'Bride-groom entry',
            ],
          ),
          ServicePackage(
            id: 'svc-002',
            title: 'Haldi + Mehendi Combo',
            fullPrice: 72000,
            advancePrice: 15000,
            description:
                'Colorful day-event styling with floral props and lounge seating.',
            inclusions: ['Floral backdrop', 'Lounge area', 'Photo booth'],
          ),
        ],
        facilities: [
          'Tent',
          'Flower decor',
          'DJ coordination',
          'Makeup room setup',
          'Parking management',
        ],
        gallery: [
          'https://images.pexels.com/photos/169198/pexels-photo-169198.jpeg?auto=compress&cs=tinysrgb&w=1200',
          'https://images.pexels.com/photos/587741/pexels-photo-587741.jpeg?auto=compress&cs=tinysrgb&w=1200',
          'https://images.pexels.com/photos/265947/pexels-photo-265947.jpeg?auto=compress&cs=tinysrgb&w=1200',
        ],
        profileImage:
            'https://images.pexels.com/photos/1058277/pexels-photo-1058277.jpeg?auto=compress&cs=tinysrgb&w=800',
        rating: 4.8,
        completedEvents: 146,
        isVerified: true,
        uniqueCode: 'ORG-LKO-908',
        reviews: [
          ReviewItem(
            userName: 'Pooja',
            rating: 5,
            comment: 'Shaadi setup bahut classy tha aur team disciplined thi.',
          ),
          ReviewItem(
            userName: 'Ankit',
            rating: 4,
            comment: 'Decoration aur catering dono solid the.',
          ),
        ],
      ),
      OrganizerProfile(
        id: 'org-002',
        ownerUserId: 'own-party-02',
        businessName: 'Birthday Bliss Studio',
        ownerName: 'Nisha Khan',
        phone: '9871200011',
        email: 'hello@birthdaybliss.app',
        state: 'Delhi',
        district: 'South Delhi',
        address: 'Saket, New Delhi',
        categories: ['Birthday', 'Balloon Decor', 'Theme Party'],
        about:
            'Kids birthday themes, balloon styling, cake table setup, entry arch, and return gift counters.',
        services: [
          ServicePackage(
            id: 'svc-003',
            title: 'Kids Birthday Theme Decor',
            fullPrice: 24000,
            advancePrice: 5000,
            description:
                'Theme wall, balloons, cake table, welcome standee, and photo corner.',
            inclusions: [
              'Balloon arch',
              'Theme backdrop',
              'Cake table',
              'Welcome board',
            ],
          ),
          ServicePackage(
            id: 'svc-004',
            title: 'Home Birthday Mini Package',
            fullPrice: 9500,
            advancePrice: 2500,
            description: 'Compact decoration for home celebrations.',
            inclusions: ['Name foil set', 'Ceiling balloons', 'Cake corner'],
          ),
        ],
        facilities: [
          'Theme planning',
          'Balloon decor',
          'Cake coordination',
          'Return gift styling',
        ],
        gallery: [
          'https://images.pexels.com/photos/796606/pexels-photo-796606.jpeg?auto=compress&cs=tinysrgb&w=1200',
          'https://images.pexels.com/photos/3171837/pexels-photo-3171837.jpeg?auto=compress&cs=tinysrgb&w=1200',
          'https://images.pexels.com/photos/1729797/pexels-photo-1729797.jpeg?auto=compress&cs=tinysrgb&w=1200',
        ],
        profileImage:
            'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=800',
        rating: 4.7,
        completedEvents: 211,
        isVerified: true,
        uniqueCode: 'ORG-DL-221',
        reviews: [
          ReviewItem(
            userName: 'Sanya',
            rating: 5,
            comment:
                'Birthday decoration exactly waise hi mila jaisa photo me tha.',
          ),
        ],
      ),
      OrganizerProfile(
        id: 'org-003',
        ownerUserId: 'own-event-03',
        businessName: 'Grand Tent & Events',
        ownerName: 'Farhan Ali',
        phone: '9988776655',
        email: 'grandtent@planora.app',
        state: 'Bihar',
        district: 'Patna',
        address: 'Boring Road, Patna',
        categories: ['Tent', 'Corporate', 'Wedding'],
        about:
            'Tent house, stage, chairs, sound, light, catering counters, and full event setup for medium to large functions.',
        services: [
          ServicePackage(
            id: 'svc-005',
            title: 'Tent House Full Setup',
            fullPrice: 65000,
            advancePrice: 12000,
            description: 'Tent, seating, stage, sound, and dining arrangement.',
            inclusions: ['Tent', 'Chairs', 'Dining', 'Sound'],
          ),
          ServicePackage(
            id: 'svc-006',
            title: 'Corporate Stage Setup',
            fullPrice: 38000,
            advancePrice: 8000,
            description:
                'Formal event setup for seminars and office functions.',
            inclusions: ['Backdrop', 'Stage', 'PA system', 'Audience seating'],
          ),
        ],
        facilities: [
          'Sound',
          'Light',
          'Tent',
          'Generator',
          'Catering counters',
        ],
        gallery: [
          'https://images.pexels.com/photos/2747449/pexels-photo-2747449.jpeg?auto=compress&cs=tinysrgb&w=1200',
          'https://images.pexels.com/photos/7180614/pexels-photo-7180614.jpeg?auto=compress&cs=tinysrgb&w=1200',
        ],
        profileImage:
            'https://images.pexels.com/photos/3777571/pexels-photo-3777571.jpeg?auto=compress&cs=tinysrgb&w=800',
        rating: 4.5,
        completedEvents: 95,
        isVerified: false,
        uniqueCode: 'ORG-PTN-114',
        reviews: [
          ReviewItem(
            userName: 'Deepak',
            rating: 4,
            comment: 'Tent setup time pe ho gaya tha aur staff helpful tha.',
          ),
        ],
      ),
    ];
  }

  List<BookingItem> bookings() {
    final now = DateTime.now();
    return [
      BookingItem(
        id: _uuid.v4(),
        userId: 'usr-001',
        userName: 'Riya Sharma',
        userPhone: '9876543210',
        organizerId: 'org-002',
        organizerName: 'Birthday Bliss Studio',
        serviceTitle: 'Kids Birthday Theme Decor',
        eventType: 'Birthday',
        eventDate: now.add(const Duration(days: 11)),
        eventAddress: 'Aliganj, Lucknow',
        advancePaid: 5000,
        fullBudget: 24000,
        notes: 'Frozen theme with blue and white balloons.',
        createdAt: now.subtract(const Duration(days: 1)),
        status: BookingStatus.confirmed,
      ),
      BookingItem(
        id: _uuid.v4(),
        userId: 'usr-demo-organizer',
        userName: 'Demo Client',
        userPhone: '9898989898',
        organizerId: 'org-001',
        organizerName: 'Royal Shaadi Planners',
        serviceTitle: 'Premium Wedding Setup',
        eventType: 'Wedding',
        eventDate: now.add(const Duration(days: 20)),
        eventAddress: 'Hazratganj, Lucknow',
        advancePaid: 35000,
        fullBudget: 175000,
        notes: 'Need full floral pastel setup.',
        createdAt: now.subtract(const Duration(days: 2)),
        status: BookingStatus.pending,
      ),
    ];
  }

  List<NotificationItem> notifications() {
    final now = DateTime.now();
    return [
      NotificationItem(
        id: _uuid.v4(),
        title: 'Booking Confirmed',
        body: 'Birthday Bliss Studio ne aapki booking confirm kar di hai.',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      NotificationItem(
        id: _uuid.v4(),
        title: 'Top Organizer Nearby',
        body: 'Lucknow me 4.8 rated wedding planner available hai.',
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
    ];
  }

  List<String> categories() => const [
    'All',
    'Birthday',
    'Wedding',
    'Anniversary',
    'Baby Shower',
    'Tent',
    'Decoration',
    'Catering',
    'Photography',
    'Corporate',
  ];

  Map<String, List<String>> locations() => const {
    'All States': ['All Districts'],
    'Andhra Pradesh': ['All Districts', 'Visakhapatnam', 'Vijayawada'],
    'Arunachal Pradesh': ['All Districts', 'Itanagar', 'Tawang'],
    'Assam': ['All Districts', 'Guwahati', 'Silchar'],
    'Bihar': ['All Districts', 'Patna', 'Gaya'],
    'Chhattisgarh': ['All Districts', 'Raipur', 'Bilaspur'],
    'Goa': ['All Districts', 'North Goa', 'South Goa'],
    'Gujarat': ['All Districts', 'Ahmedabad', 'Surat'],
    'Haryana': ['All Districts', 'Gurugram', 'Faridabad'],
    'Himachal Pradesh': ['All Districts', 'Shimla', 'Mandi'],
    'Jharkhand': ['All Districts', 'Ranchi', 'Jamshedpur'],
    'Karnataka': ['All Districts', 'Bengaluru', 'Mysuru'],
    'Kerala': ['All Districts', 'Kochi', 'Thiruvananthapuram'],
    'Madhya Pradesh': ['All Districts', 'Bhopal', 'Indore'],
    'Maharashtra': ['All Districts', 'Mumbai', 'Pune'],
    'Manipur': ['All Districts', 'Imphal', 'Churachandpur'],
    'Meghalaya': ['All Districts', 'Shillong', 'Tura'],
    'Mizoram': ['All Districts', 'Aizawl', 'Lunglei'],
    'Nagaland': ['All Districts', 'Kohima', 'Dimapur'],
    'Odisha': ['All Districts', 'Bhubaneswar', 'Cuttack'],
    'Punjab': ['All Districts', 'Ludhiana', 'Amritsar'],
    'Rajasthan': ['All Districts', 'Jaipur', 'Jodhpur'],
    'Sikkim': ['All Districts', 'Gangtok', 'Namchi'],
    'Tamil Nadu': ['All Districts', 'Chennai', 'Coimbatore'],
    'Telangana': ['All Districts', 'Hyderabad', 'Warangal'],
    'Tripura': ['All Districts', 'Agartala', 'Dharmanagar'],
    'Uttar Pradesh': ['All Districts', 'Lucknow', 'Kanpur'],
    'Uttarakhand': ['All Districts', 'Dehradun', 'Haridwar'],
    'West Bengal': ['All Districts', 'Kolkata', 'Siliguri'],
    'Andaman and Nicobar Islands': ['All Districts', 'Port Blair'],
    'Chandigarh': ['All Districts', 'Chandigarh'],
    'Dadra and Nagar Haveli and Daman and Diu': [
      'All Districts',
      'Daman',
      'Silvassa',
    ],
    'Delhi': ['All Districts', 'South Delhi', 'North Delhi'],
    'Jammu and Kashmir': ['All Districts', 'Srinagar', 'Jammu'],
    'Ladakh': ['All Districts', 'Leh', 'Kargil'],
    'Lakshadweep': ['All Districts', 'Kavaratti'],
    'Puducherry': ['All Districts', 'Puducherry', 'Karaikal'],
  };
}
