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
    public class TUYEN_DUNG_NHANVIENsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: TUYEN_DUNG_NHANVIENs
        public ActionResult Index()
        {
            var tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Include(t => t.NHANVIEN).Include(t => t.UNGVIEN);
            return View(tUYEN_DUNG_NHANVIEN.ToList());
        }

        // GET: TUYEN_DUNG_NHANVIENs/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Find(id);
            if (tUYEN_DUNG_NHANVIEN == null)
            {
                return HttpNotFound();
            }
            return View(tUYEN_DUNG_NHANVIEN);
        }

        // GET: TUYEN_DUNG_NHANVIENs/Create
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN");
            return View();
        }

        // POST: TUYEN_DUNG_NHANVIENs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MATD,MAUV,MANV,NGAYTUYEN,GHI_CHU")] TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.TUYEN_DUNG_NHANVIEN.Add(tUYEN_DUNG_NHANVIEN);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
                
                ModelState.AddModelError("", "Không thể tạo mới thông tin tuyển dụng. Lỗi: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tUYEN_DUNG_NHANVIEN.MANV);
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", tUYEN_DUNG_NHANVIEN.MAUV);
            return View(tUYEN_DUNG_NHANVIEN);
        }

        // GET: TUYEN_DUNG_NHANVIENs/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Find(id);
            if (tUYEN_DUNG_NHANVIEN == null)
            {
                return HttpNotFound();
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tUYEN_DUNG_NHANVIEN.MANV);
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", tUYEN_DUNG_NHANVIEN.MAUV);
            return View(tUYEN_DUNG_NHANVIEN);
        }

        // POST: TUYEN_DUNG_NHANVIENs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MATD,MAUV,MANV,NGAYTUYEN,GHI_CHU")] TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.Entry(tUYEN_DUNG_NHANVIEN).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Lỗi cập nhật dữ liệu: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tUYEN_DUNG_NHANVIEN.MANV);
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", tUYEN_DUNG_NHANVIEN.MAUV);
            return View(tUYEN_DUNG_NHANVIEN);
        }

        // GET: TUYEN_DUNG_NHANVIENs/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Find(id);
            if (tUYEN_DUNG_NHANVIEN == null)
            {
                return HttpNotFound();
            }
            return View(tUYEN_DUNG_NHANVIEN);
        }

        // POST: TUYEN_DUNG_NHANVIENs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Find(id);
                db.TUYEN_DUNG_NHANVIEN.Remove(tUYEN_DUNG_NHANVIEN);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                
                ViewBag.Error = "Xảy ra lỗi khi xóa bản ghi này: " + ex.Message;
                TUYEN_DUNG_NHANVIEN tUYEN_DUNG_NHANVIEN = db.TUYEN_DUNG_NHANVIEN.Find(id);
                return View(tUYEN_DUNG_NHANVIEN);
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