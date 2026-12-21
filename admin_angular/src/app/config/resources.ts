import { ResourceDef } from '../core/models';

/** Every resource shown in the dashboard. Generated from the API spec; edit freely. */
export const RESOURCES: ResourceDef[] = [
  {
    key: 'courses',
    label: 'Courses',
    singular: 'Course',
    icon: 'school',
    route: 'courses',
    fields: [
      {
        name: 'title',
        label: 'Title',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'description',
        label: 'Description',
        type: 'text'
      },
      {
        name: 'level',
        label: 'Level',
        type: 'enum',
        list: true,
        options: [
          'a1',
          'a2',
          'b1',
          'b2',
          'c1',
          'c2'
        ]
      },
      {
        name: 'language',
        label: 'Language',
        type: 'string',
        list: true
      },
      {
        name: 'coverUrl',
        label: 'Cover Url',
        type: 'string'
      },
      {
        name: 'isPremium',
        label: 'Is Premium',
        type: 'bool',
        list: true
      },
      {
        name: 'isPublished',
        label: 'Is Published',
        type: 'bool',
        list: true
      }
    ]
  },
  {
    key: 'lessons',
    label: 'Lessons',
    singular: 'Lesson',
    icon: 'play_circle',
    route: 'lessons',
    fields: [
      {
        name: 'course',
        label: 'Course',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'courses',
        display: 'title'
      },
      {
        name: 'title',
        label: 'Title',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'videoUrl',
        label: 'Video Url',
        type: 'string',
        required: true
      },
      {
        name: 'subtitles',
        label: 'Subtitles',
        type: 'jsonArray'
      },
      {
        name: 'durationSec',
        label: 'Duration Sec',
        type: 'int',
        list: true
      },
      {
        name: 'sortOrder',
        label: 'Sort Order',
        type: 'int',
        list: true
      }
    ]
  },
  {
    key: 'vocabulary',
    label: 'Vocabulary',
    singular: 'Vocabulary Item',
    icon: 'translate',
    route: 'vocabulary',
    fields: [
      {
        name: 'lesson',
        label: 'Lesson',
        type: 'relation',
        list: true,
        relationRoute: 'lessons',
        display: 'title'
      },
      {
        name: 'word',
        label: 'Word',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'meaningAr',
        label: 'Meaning Ar',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'example',
        label: 'Example',
        type: 'text'
      },
      {
        name: 'audioUrl',
        label: 'Audio Url',
        type: 'string'
      }
    ]
  },
  {
    key: 'progress',
    label: 'Progress',
    singular: 'Lesson Progress',
    icon: 'insights',
    route: 'progress',
    fields: [
      {
        name: 'student',
        label: 'Student',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'users',
        display: 'fullName'
      },
      {
        name: 'lesson',
        label: 'Lesson',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'lessons',
        display: 'title'
      },
      {
        name: 'watchedSec',
        label: 'Watched Sec',
        type: 'int',
        list: true
      },
      {
        name: 'completed',
        label: 'Completed',
        type: 'bool',
        list: true
      },
      {
        name: 'savedWords',
        label: 'Saved Words',
        type: 'jsonArray'
      }
    ]
  },
  {
    key: 'subscriptions',
    label: 'Subscriptions',
    singular: 'Subscription',
    icon: 'workspace_premium',
    route: 'subscriptions',
    fields: [
      {
        name: 'student',
        label: 'Student',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'users',
        display: 'fullName'
      },
      {
        name: 'plan',
        label: 'Plan',
        type: 'enum',
        list: true,
        options: [
          'free',
          'premium'
        ]
      },
      {
        name: 'startsAt',
        label: 'Starts At',
        type: 'date',
        required: true,
        list: true
      },
      {
        name: 'endsAt',
        label: 'Ends At',
        type: 'date',
        list: true
      },
      {
        name: 'isActive',
        label: 'Is Active',
        type: 'bool',
        list: true
      }
    ]
  },
  {
    key: 'users',
    label: 'Users',
    singular: 'User',
    icon: 'group',
    route: 'users',
    canCreate: false,
    fields: [
      {
        name: 'fullName',
        label: 'Full name',
        type: 'string',
        list: true
      },
      {
        name: 'email',
        label: 'Email',
        type: 'string',
        list: true,
        readOnly: true
      },
      {
        name: 'phone',
        label: 'Phone',
        type: 'string',
        list: true
      },
      {
        name: 'role',
        label: 'Role',
        type: 'enum',
        options: [
          'admin',
          'student'
        ],
        list: true
      },
      {
        name: 'isActive',
        label: 'Active',
        type: 'bool',
        list: true
      }
    ]
  }
];
