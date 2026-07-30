const form = document.getElementById('bookingForm');
const bookingMessage = document.getElementById('bookingMessage');
const checkIn = document.getElementById('checkIn');
const checkOut = document.getElementById('checkOut');
const guests = document.getElementById('guests');
const roomType = document.getElementById('roomType');

const today = new Date();
const tomorrow = new Date(today);
tomorrow.setDate(today.getDate() + 1);

const formatDate = (date) => {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
};

const setDefaultDates = () => {
  if (checkIn) {
    checkIn.min = formatDate(today);
    if (!checkIn.value) checkIn.value = formatDate(today);
  }

  if (checkOut) {
    checkOut.min = formatDate(tomorrow);
    if (!checkOut.value) checkOut.value = formatDate(tomorrow);
  }
};

const saveBooking = (booking) => {
  try {
    const previous = JSON.parse(localStorage.getItem('royalStayBookings') || '[]');
    previous.push(booking);
    localStorage.setItem('royalStayBookings', JSON.stringify(previous));
  } catch (error) {
    console.warn('Booking storage is unavailable:', error);
  }
};

setDefaultDates();

if (form) {
  form.addEventListener('submit', (event) => {
    event.preventDefault();

    if (!checkIn || !checkOut || !guests || !roomType) return;

    if (checkOut.value <= checkIn.value) {
      if (bookingMessage) {
        bookingMessage.textContent = 'Check-out date must be after check-in date.';
      }
      return;
    }

    const booking = {
      checkIn: checkIn.value,
      checkOut: checkOut.value,
      guests: guests.value,
      roomType: roomType.value,
      createdAt: new Date().toLocaleString(),
    };

    saveBooking(booking);

    if (bookingMessage) {
      bookingMessage.textContent = `Reservation request received for ${booking.roomType} for ${booking.guests} guest(s). We will confirm shortly.`;
    }
  });
}

document.querySelectorAll('.mini-btn').forEach((button) => {
  button.addEventListener('click', () => {
    if (roomType) roomType.value = button.dataset.room;
    if (bookingMessage) {
      bookingMessage.textContent = `${button.dataset.room} selected. Complete your dates and confirm your stay.`;
    }
    const bookingSection = document.getElementById('booking');
    if (bookingSection) {
      bookingSection.scrollIntoView({ behavior: 'smooth' });
    }
  });
});
