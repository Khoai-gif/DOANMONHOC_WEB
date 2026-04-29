using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class BANGCAPNVsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: BANGCAPNVs
        public ActionResult Index()
        {
            var bANGCAPNVs = db.BANGCAPNVs.Include(b => b.BANGCAP).Include(b => b.NHANVIEN);
            return View(bANGCAPNVs.ToList());
        }

        // GET: BANGCAPNVs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAPNV bANGCAPNV = db.BANGCAPNVs.Find(id);
            if (bANGCAPNV == null)
            {
                return HttpNotFound();
            }
            return View(bANGCAPNV);
        }

        // GET: BANGCAPNVs/Create
        public ActionResult Create()
        {
            ViewBag.MABC = new SelectList(db.BANGCAPs, "MABC", "TENBC");
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        // POST: BANGCAPNVs/Create
        // To protect from overposting attacks, enable the specific properties you want to bind to, for 
        // more details see https://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANV,MABC,NGAYCAP")] BANGCAPNV bANGCAPNV)
        {
            if (ModelState.IsValid)
            {
                db.BANGCAPNVs.Add(bANGCAPNV);
                db.SaveChanges();
                return RedirectToAction("Index");
            }

            ViewBag.MABC = new SelectList(db.BANGCAPs, "MABC", "TENBC", bANGCAPNV.MABC);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", bANGCAPNV.MANV);
            return View(bANGCAPNV);
        }

        // GET: BANGCAPNVs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAPNV bANGCAPNV = db.BANGCAPNVs.Find(id);
            if (bANGCAPNV == null)
            {
                return HttpNotFound();
            }
            ViewBag.MABC = new SelectList(db.BANGCAPs, "MABC", "TENBC", bANGCAPNV.MABC);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", bANGCAPNV.MANV);
            return View(bANGCAPNV);
        }

        // POST: BANGCAPNVs/Edit/5
        // To protect from overposting attacks, enable the specific properties you want to bind to, for 
        // more details see https://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MANV,MABC,NGAYCAP")] BANGCAPNV bANGCAPNV)
        {
            if (ModelState.IsValid)
            {
                db.Entry(bANGCAPNV).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            ViewBag.MABC = new SelectList(db.BANGCAPs, "MABC", "TENBC", bANGCAPNV.MABC);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", bANGCAPNV.MANV);
            return View(bANGCAPNV);
        }

        // GET: BANGCAPNVs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAPNV bANGCAPNV = db.BANGCAPNVs.Find(id);
            if (bANGCAPNV == null)
            {
                return HttpNotFound();
            }
            return View(bANGCAPNV);
        }

        // POST: BANGCAPNVs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            BANGCAPNV bANGCAPNV = db.BANGCAPNVs.Find(id);
            db.BANGCAPNVs.Remove(bANGCAPNV);
            db.SaveChanges();
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
