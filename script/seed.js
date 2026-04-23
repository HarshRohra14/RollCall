var admin = require("firebase-admin");
var serviceAccount = require("./attend-track-c9c82-firebase-adminsdk-fbsvc-2c2dfa0b59.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: "https://attend-track-c9c82-default-rtdb.firebaseio.com" // updated to use default DB domain logic, though Firestore is autonomous
});

const db = admin.firestore();

const users = [
  { email: 'student@demo.com', password: 'password123', role: 'student' },
  { email: 'teacher@demo.com', password: 'password123', role: 'staff' },
  { email: 'admin@demo.com', password: 'password123', role: 'admin' }
];

async function seed() {
  for (const user of users) {
    try {
      const userRecord = await admin.auth().createUser({
        email: user.email,
        password: user.password,
        displayName: user.role
      });
      console.log(`Successfully created new user:`, userRecord.uid);
      
      await db.collection('users').doc(userRecord.uid).set({
        role: user.role,
        email: user.email
      });
      console.log(`Saved ${user.role} role to Firestore for ${user.email}`);

      // If student, let's also initialize their attendance doc to prevent errors just in case
      if (user.role === 'student') {
        await db.collection('attendance').doc(userRecord.uid).set({
           'MCA101': { attendance: [] }
        }, {merge: true});
      }

    } catch (error) {
      console.log('Error creating new user:', error.message); // likely already exists
    }
  }
}

seed().then(() => {
  console.log("Seeding complete!");
  process.exit();
});
