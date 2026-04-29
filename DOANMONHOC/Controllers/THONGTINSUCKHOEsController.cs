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
    public class THONGTINSUCKHOEsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: THONGTINSUCKHOEs
        public ActionResult Index()
        {
            var tHONGTINSUCKHOEs = db.THONGTINSUCKHOEs.Include(t => t.NHANVIEN);
            return View(tHONGTINSUCKHOEs.ToList());
        }

        // GET: THONGTINSUCKHOEs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THONGTINSUCKHOE tHONGTINSUCKHOE = db.THONGTINSUCKHOEs.Find(id);
            if (tHONGTINSUCKHOE == null)
            {
                return HttpNotFound();
            }
            return View(tHONGTINSUCKHOE);
        }

        // GET: THONGTINSUCKHOEs/Create
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        // POST: THONGTINSUCKHOEs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANV,CHIEUCAO,CANNANG,TIENSUBENH,THILUCTREN10,NGAYCAPNHAT")] THONGTINSUCKHOE tHONGTINSUCKHOE)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.THONGTINSUCKHOEs.Add(tHONGTINSUCKHOE);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
          
                ModelState.AddModelError("", "Lỗi khi thêm mới: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINSUCKHOE.MANV);
            return View(tHONGTINSUCKHOE);
        }

        // GET: THONGTINSUCKHOEs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THONGTINSUCKHOE tHONGTINSUCKHOE = db.THONGTINSUCKHOEs.Find(id);
            if (tHONGTINSUCKHOE == null)
            {
                return HttpNotFound();
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINSUCKHOE.MANV);
            return View(tHONGTINSUCKHOE);
        }

        // POST: THONGTINSUCKHOEs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MANV,CHIEUCAO,CANNANG,TIENSUBENH,THILUCTREN10,NGAYCAPNHAT")] THONGTINSUCKHOE tHONGTINSUCKHOE)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    db.Entry(tHONGTINSUCKHOE).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Lỗi khi cập nhật: " + ex.Message);
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINSUCKHOE.MANV);
            return View(tHONGTINSUCKHOE);
        }

        // GET: THONGTINSUCKHOEs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            THONGTINSUCKHOE tHONGTINSUCKHOE = db.THONGTINSUCKHOEs.Find(id);
            if (tHONGTINSUCKHOE == null)
            {
                return HttpNotFound();
            }
            return View(tHONGTINSUCKHOE);
        }

        // POST: THONGTINSUCKHOEs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                THONGTINSUCKHOE tHONGTINSUCKHOE = db.THONGTINSUCKHOEs.Find(id);
                db.THONGTINSUCKHOEs.Remove(tHONGTINSUCKHOE);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
               
                ViewBag.Error = "Không thể xóa thông tin này. Chi tiết: " + ex.Message;
                THONGTINSUCKHOE tHONGTINSUCKHOE = db.THONGTINSUCKHOEs.Find(id);
                return View(tHONGTINSUCKHOE);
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