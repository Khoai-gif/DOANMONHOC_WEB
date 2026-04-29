using DOANMONHOC.Models;
using DOANMONHOC.Models.Hash;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;

namespace DOANMONHOC.Controllers
{
    public class TAIKHOANNHANVIENsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // Hàm hỗ trợ hiển thị danh sách quyền Admin/User
        private void PopulateRoleList(object selectedValue = null)
        {
            var roleList = new List<SelectListItem>
            {
                new SelectListItem { Text = " Quản trị viên (Admin)", Value = "Admin" },
                new SelectListItem { Text = " Nhân viên (User)", Value = "User" }
            };
            ViewBag.QUYEN = new SelectList(roleList, "Value", "Text", selectedValue);
        }

        // 1. INDEX
        public ActionResult Index()
        {
            var tAIKHOANNHANVIENs = db.TAIKHOANNHANVIENs.Include(t => t.NHANVIEN);
            return View(tAIKHOANNHANVIENs.ToList());
        }

        // 2. DETAILS
        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            TAIKHOANNHANVIEN tAIKHOANNHANVIEN = db.TAIKHOANNHANVIENs.Find(id);
            if (tAIKHOANNHANVIEN == null) return HttpNotFound();
            return View(tAIKHOANNHANVIEN);
        }

        // 3. CREATE (GET)
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            PopulateRoleList();
            return View();
        }

        // 4. CREATE (POST) 
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "TENDANGNHAP,MATKHAU,MANV,QUYEN")] TAIKHOANNHANVIEN tAIKHOANNHANVIEN)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    // --- BĂM MẬT KHẨU TẠI ĐÂY ---
                    if (!string.IsNullOrEmpty(tAIKHOANNHANVIEN.MATKHAU))
                    {
                        tAIKHOANNHANVIEN.MATKHAU = PasswordHasher.Hash(tAIKHOANNHANVIEN.MATKHAU);
                    }

                    db.TAIKHOANNHANVIENs.Add(tAIKHOANNHANVIEN);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi lưu dữ liệu: " + ex.Message);
                }
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tAIKHOANNHANVIEN.MANV);
            PopulateRoleList(tAIKHOANNHANVIEN.QUYEN);
            return View(tAIKHOANNHANVIEN);
        }

        // 5. EDIT (GET)
        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            TAIKHOANNHANVIEN tAIKHOANNHANVIEN = db.TAIKHOANNHANVIENs.Find(id);
            if (tAIKHOANNHANVIEN == null) return HttpNotFound();

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tAIKHOANNHANVIEN.MANV);
            PopulateRoleList(tAIKHOANNHANVIEN.QUYEN);
            return View(tAIKHOANNHANVIEN);
        }

        // 6. EDIT (POST) 
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "TENDANGNHAP,MATKHAU,MANV,QUYEN")] TAIKHOANNHANVIEN tAIKHOANNHANVIEN)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    // --- BĂM MẬT KHẨU MỚI  ---
                    if (!string.IsNullOrEmpty(tAIKHOANNHANVIEN.MATKHAU))
                    {
                        tAIKHOANNHANVIEN.MATKHAU = PasswordHasher.Hash(tAIKHOANNHANVIEN.MATKHAU);
                    }

                    db.Entry(tAIKHOANNHANVIEN).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi cập nhật: " + ex.Message);
                }
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tAIKHOANNHANVIEN.MANV);
            PopulateRoleList(tAIKHOANNHANVIEN.QUYEN);
            return View(tAIKHOANNHANVIEN);
        }

        // 7. DELETE (GET)
        public ActionResult Delete(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            TAIKHOANNHANVIEN tAIKHOANNHANVIEN = db.TAIKHOANNHANVIENs.Find(id);
            if (tAIKHOANNHANVIEN == null) return HttpNotFound();
            return View(tAIKHOANNHANVIEN);
        }

        // 8. DELETE (POST)
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                TAIKHOANNHANVIEN tAIKHOANNHANVIEN = db.TAIKHOANNHANVIENs.Find(id);
                db.TAIKHOANNHANVIENs.Remove(tAIKHOANNHANVIEN);
                db.SaveChanges();
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi xóa tài khoản: " + ex.Message;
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