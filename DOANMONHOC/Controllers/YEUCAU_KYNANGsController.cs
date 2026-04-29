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
    public class YEUCAU_KYNANGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: YEUCAU_KYNANGs
        public ActionResult Index()
        {
            var yEUCAU_KYNANG = db.YEUCAU_KYNANG.Include(y => y.CHUCVU).Include(y => y.KYNANG);
            return View(yEUCAU_KYNANG.ToList());
        }

        // GET: YEUCAU_KYNANGs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            YEUCAU_KYNANG yEUCAU_KYNANG = db.YEUCAU_KYNANG.Find(id);
            if (yEUCAU_KYNANG == null)
            {
                return HttpNotFound();
            }
            return View(yEUCAU_KYNANG);
        }

        // GET: YEUCAU_KYNANGs/Create
        public ActionResult Create()
        {
            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV");
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN");
            return View();
        }

        // POST: YEUCAU_KYNANGs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MACV,MAKN,MUCDO")] YEUCAU_KYNANG yEUCAU_KYNANG)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.YEUCAU_KYNANG.Add(yEUCAU_KYNANG);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
             
                ModelState.AddModelError("", "Không thể thêm yêu cầu kỹ năng. Lỗi: " + ex.Message);
            }

            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV", yEUCAU_KYNANG.MACV);
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", yEUCAU_KYNANG.MAKN);
            return View(yEUCAU_KYNANG);
        }

        // GET: YEUCAU_KYNANGs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            YEUCAU_KYNANG yEUCAU_KYNANG = db.YEUCAU_KYNANG.Find(id);
            if (yEUCAU_KYNANG == null)
            {
                return HttpNotFound();
            }
            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV", yEUCAU_KYNANG.MACV);
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", yEUCAU_KYNANG.MAKN);
            return View(yEUCAU_KYNANG);
        }

        // POST: YEUCAU_KYNANGs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MACV,MAKN,MUCDO")] YEUCAU_KYNANG yEUCAU_KYNANG)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.Entry(yEUCAU_KYNANG).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Lỗi khi cập nhật yêu cầu kỹ năng: " + ex.Message);
            }

            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV", yEUCAU_KYNANG.MACV);
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", yEUCAU_KYNANG.MAKN);
            return View(yEUCAU_KYNANG);
        }

        // GET: YEUCAU_KYNANGs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            YEUCAU_KYNANG yEUCAU_KYNANG = db.YEUCAU_KYNANG.Find(id);
            if (yEUCAU_KYNANG == null)
            {
                return HttpNotFound();
            }
            return View(yEUCAU_KYNANG);
        }

        // POST: YEUCAU_KYNANGs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                YEUCAU_KYNANG yEUCAU_KYNANG = db.YEUCAU_KYNANG.Find(id);
                db.YEUCAU_KYNANG.Remove(yEUCAU_KYNANG);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                // Trả về view kèm lỗi nếu không xóa được
                ViewBag.Error = "Lỗi khi xóa: " + ex.Message;
                YEUCAU_KYNANG yEUCAU_KYNANG = db.YEUCAU_KYNANG.Find(id);
                return View(yEUCAU_KYNANG);
            }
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