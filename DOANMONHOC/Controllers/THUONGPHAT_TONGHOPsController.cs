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
    public class THUONGPHAT_TONGHOPsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: THUONGPHAT_TONGHOPs
        public ActionResult Index()
        {
            var tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Include(t => t.NHANVIEN);
            return View(tHUONGPHAT_TONGHOP.ToList());
        }

        // GET: THUONGPHAT_TONGHOPs/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Find(id);
            if (tHUONGPHAT_TONGHOP == null)
            {
                return HttpNotFound();
            }
            return View(tHUONGPHAT_TONGHOP);
        }

        // GET: THUONGPHAT_TONGHOPs/Create
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        // POST: THUONGPHAT_TONGHOPs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MATP,MANV,LOAI,SOTIEN,HE_SO,LYDO,NGAY_APDUNG,GHICHU")] THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.THUONGPHAT_TONGHOP.Add(tHUONGPHAT_TONGHOP);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
         
                ModelState.AddModelError("", "Không thể thêm mới dữ liệu. Chi tiết lỗi: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHUONGPHAT_TONGHOP.MANV);
            return View(tHUONGPHAT_TONGHOP);
        }

        // GET: THUONGPHAT_TONGHOPs/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Find(id);
            if (tHUONGPHAT_TONGHOP == null)
            {
                return HttpNotFound();
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHUONGPHAT_TONGHOP.MANV);
            return View(tHUONGPHAT_TONGHOP);
        }

        // POST: THUONGPHAT_TONGHOPs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MATP,MANV,LOAI,SOTIEN,HE_SO,LYDO,NGAY_APDUNG,GHICHU")] THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.Entry(tHUONGPHAT_TONGHOP).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Lỗi khi cập nhật thông tin: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHUONGPHAT_TONGHOP.MANV);
            return View(tHUONGPHAT_TONGHOP);
        }

        // GET: THUONGPHAT_TONGHOPs/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Find(id);
            if (tHUONGPHAT_TONGHOP == null)
            {
                return HttpNotFound();
            }
            return View(tHUONGPHAT_TONGHOP);
        }

        // POST: THUONGPHAT_TONGHOPs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Find(id);
                db.THUONGPHAT_TONGHOP.Remove(tHUONGPHAT_TONGHOP);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
              
                ViewBag.Error = "Lỗi khi xóa bản ghi: " + ex.Message;
                THUONGPHAT_TONGHOP tHUONGPHAT_TONGHOP = db.THUONGPHAT_TONGHOP.Find(id);
                return View(tHUONGPHAT_TONGHOP);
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