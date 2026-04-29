using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Globalization; // Cần thêm thư viện này để ép kiểu ngày tháng chính xác
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class DANHMUC_NGAYLEsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: DANHMUC_NGAYLEs
        public ActionResult Index()
        {
            var list = db.DANHMUC_NGAYLE.OrderBy(x => x.NGAY).ToList();
            return View(list);
        }

        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

          
            DateTime ngayKey = DateTime.ParseExact(id, "ddMMyyyy", null);

            
            var dANHMUC_NGAYLE = db.DANHMUC_NGAYLE.Find(ngayKey);

            if (dANHMUC_NGAYLE == null) return HttpNotFound();
            return View(dANHMUC_NGAYLE);
        }

        public ActionResult Create()
        {
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "NGAY,TEN_NGAYLE")] DANHMUC_NGAYLE dANHMUC_NGAYLE)
        {
            if (ModelState.IsValid)
            {
                var checkExist = db.DANHMUC_NGAYLE.Find(dANHMUC_NGAYLE.NGAY);
                if (checkExist != null)
                {
                    ModelState.AddModelError("", "Ngày lễ này đã tồn tại trong hệ thống rồi!");
                    return View(dANHMUC_NGAYLE);
                }

                db.DANHMUC_NGAYLE.Add(dANHMUC_NGAYLE);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(dANHMUC_NGAYLE);
        }

        // GET: DANHMUC_NGAYLEs/Edit/30-04-2026
        public ActionResult Edit(string id) 
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            
            DateTime ngayKey = DateTime.ParseExact(id, "ddMMyyyy", null);

            var dANHMUC_NGAYLE = db.DANHMUC_NGAYLE.Find(ngayKey);
            if (dANHMUC_NGAYLE == null) return HttpNotFound();

            return View(dANHMUC_NGAYLE);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "NGAY,TEN_NGAYLE")] DANHMUC_NGAYLE dANHMUC_NGAYLE)
        {
            if (ModelState.IsValid)
            {
                db.Entry(dANHMUC_NGAYLE).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(dANHMUC_NGAYLE);
        }

        
        public ActionResult Delete(string id)
        {
            if (string.IsNullOrEmpty(id)) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            DateTime dt;
            if (!DateTime.TryParseExact(id, "ddMMyyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out dt))
                return HttpNotFound();

            DANHMUC_NGAYLE dANHMUC_NGAYLE = db.DANHMUC_NGAYLE.Find(dt);
            if (dANHMUC_NGAYLE == null) return HttpNotFound();

            return View(dANHMUC_NGAYLE);
        }

        // POST: DANHMUC_NGAYLEs/Delete
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            DateTime dt;
        
            if (DateTime.TryParseExact(id, "ddMMyyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out dt))
            {
                DANHMUC_NGAYLE dANHMUC_NGAYLE = db.DANHMUC_NGAYLE.Find(dt);
                if (dANHMUC_NGAYLE != null)
                {
                    db.DANHMUC_NGAYLE.Remove(dANHMUC_NGAYLE);
                    db.SaveChanges();
                }
            }
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}