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
    public class AUDIT_LOGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: AUDIT_LOGs
  
        public ActionResult Index()
        {
            var logs = db.AUDIT_LOG.OrderByDescending(x => x.ID).ToList();
            return View(logs);
        }

        // GET: AUDIT_LOGs/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            AUDIT_LOG aUDIT_LOG = db.AUDIT_LOG.Find(id);
            if (aUDIT_LOG == null)
            {
                return HttpNotFound();
            }
            return View(aUDIT_LOG);
        }

     

        // GET: AUDIT_LOGs/Delete/5
        // Chức năng này giữ lại để Admin có thể dọn dẹp các log quá cũ
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            AUDIT_LOG aUDIT_LOG = db.AUDIT_LOG.Find(id);
            if (aUDIT_LOG == null)
            {
                return HttpNotFound();
            }
            return View(aUDIT_LOG);
        }

        // POST: AUDIT_LOGs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            AUDIT_LOG aUDIT_LOG = db.AUDIT_LOG.Find(id);
            db.AUDIT_LOG.Remove(aUDIT_LOG);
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