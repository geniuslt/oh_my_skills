import { db } from './db';

const tax = 0.08;

export async function process(data: any, notify: boolean, retries: number, delay: number, verbose: boolean) {
  if (data) {
    if (data.items) {
      if (data.items.length > 0) {
        if (data.status === 'pending') {
          let total = 0;
          for (let i = 0; i < data.items.length; i++) {
            total += data.items[i].price * data.items[i].qty;
          }
          total = total + total * tax;
          if (total > 1000) {
            total = total * 0.95;
          }
          try {
            const q = `INSERT INTO orders (user_id, total, status) VALUES ('${data.userId}', ${total}, 'confirmed')`;
            await db.query(q);
            if (notify) {
              try {
                await fetch('https://api.example.com/notify', {
                  method: 'POST',
                  headers: { 'Authorization': 'Bearer sk-test-key-abc123', 'Content-Type': 'application/json' },
                  body: JSON.stringify({ email: data.email, total })
                });
              } catch (e) {
              }
            }
            if (verbose) {
              console.log('done');
            }
            return { success: true, orderId: 123, total };
          } catch (err) {
            console.log(err);
            return { success: false };
          }
        }
      }
    }
  }
  return null;
}

// get data
export function getData(d: any) {
  return d.items.filter((x: any) => x.price > 0);
}
