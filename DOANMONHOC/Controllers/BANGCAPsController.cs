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
    public class BANGCAPsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: BANGCAPs
        public ActionResult Index()
        {
            return View(db.BANGCAPs.ToList());
        }

        // GET: BANGCAPs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAP bANGCAP = db.BANGCAPs.Find(id);
            if (bANGCAP == null)
            {
                return HttpNotFound();
            }
            return View(bANGCAP);
        }

        // GET: BANGCAPs/Create
        public ActionResult Create()
        {
            return View();
        }

        // POST: BANGCAPs/Create
        // To protect from overposting attacks, enable the specific properties you want to bind to, for 
        // more details see https://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MABC,TENBC")] BANGCAP bANGCAP)
        {
            if (ModelState.IsValid)
            {
                db.BANGCAPs.Add(bANGCAP);
                db.SaveChanges();
                return RedirectToAction("Index");
            }

            return View(bANGCAP);
        }

        // GET: BANGCAPs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAP bANGCAP = db.BANGCAPs.Find(id);
            if (bANGCAP == null)
            {
                return HttpNotFound();
            }
            return View(bANGCAP);
        }

        // POST: BANGCAPs/Edit/5
        // To protect from overposting attacks, enable the specific properties you want to bind to, for 
        // more details see https://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MABC,TENBC")] BANGCAP bANGCAP)
        {
            if (ModelState.IsValid)
            {
                db.Entry(bANGCAP).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(bANGCAP);
        }

        // GET: BANGCAPs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            BANGCAP bANGCAP = db.BANGCAPs.Find(id);
            if (bANGCAP == null)
            {
                return HttpNotFound();
            }
            return View(bANGCAP);
        }

        // POST: BANGCAPs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            BANGCAP bANGCAP = db.BANGCAPs.Find(id);
            db.BANGCAPs.Remove(bANGCAP);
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
