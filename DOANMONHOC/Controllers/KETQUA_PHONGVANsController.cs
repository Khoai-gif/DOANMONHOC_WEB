using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Data.Entity.Validation; 
using System.Linq;
using System.Net;
using System.Web.Mvc;
using DOANMONHOC.Models;
using System.Net.Mail;

namespace DOANMONHOC.Controllers
{
    public class KETQUA_PHONGVANsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // 1. TRANG DANH SÁCH
        // GET: KETQUA_PHONGVANs
        public ActionResult Index()
        {
            try
            {
                var kETQUA_PHONGVAN = db.KETQUA_PHONGVAN.Include(k => k.UNGVIEN).ToList();

                var danhSachLoc = kETQUA_PHONGVAN.Where(k =>
                    k.UNGVIEN != null &&
                    (k.UNGVIEN.TRANGTHAI.Trim().ToUpper() == "ĐÃ PV" ||
                     k.UNGVIEN.TRANGTHAI.Trim().ToUpper() == "ĐÃ PHỎNG VẤN")
                ).ToList();

                return View(danhSachLoc);
            }
            catch (Exception ex)
            {
                return Content("Lỗi tải danh sách kết quả phỏng vấn: " + ex.Message);
            }
        }

        // 2. TRANG THÊM MỚI - GET
        public ActionResult Create()
        {
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN");
            return View();
        }

        // 3. XỬ LÝ THÊM MỚI - POST
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAPV,MAUV,NGAYPV,DIEM,NHANXET,KETQUA")] KETQUA_PHONGVAN kq)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.KETQUA_PHONGVAN.Add(kq);
                    db.SaveChanges();

                    // Cập nhật số lượng cho vị trí tuyển dụng
                    UpdateTienDoViTri(kq.MAUV);

                    TempData["SuccessMessage"] = "Thêm kết quả thành công!";
                    return RedirectToAction("Index");
                }
                catch (DbEntityValidationException dbEx)
                {
                    foreach (var valErrors in dbEx.EntityValidationErrors)
                    {
                        foreach (var error in valErrors.ValidationErrors)
                        {
                            ModelState.AddModelError("", "Lỗi nhập liệu: " + error.ErrorMessage);
                        }
                    }
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi hệ thống: " + ex.Message);
                }
            }
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", kq.MAUV);
            return View(kq);
        }

        // 4. TRANG CHỈNH SỬA - GET
        public ActionResult Edit(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            var kq = db.KETQUA_PHONGVAN.Find(id);
            if (kq == null) return HttpNotFound();
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", kq.MAUV);
            return View(kq);
        }

        // 5. XỬ LÝ CHỈNH SỬA - POST
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAPV,MAUV,NGAYPV,DIEM,NHANXET,KETQUA")] KETQUA_PHONGVAN kq)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(kq).State = EntityState.Modified;
                    db.SaveChanges();

                    // Cập nhật số lượng cho vị trí tuyển dụng
                    UpdateTienDoViTri(kq.MAUV);

                    TempData["SuccessMessage"] = "Cập nhật thành công!";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi khi cập nhật: " + ex.Message);
                }
            }
            ViewBag.MAUV = new SelectList(db.UNGVIENs, "MAUV", "HOTEN", kq.MAUV);
            return View(kq);
        }

        // 6. XỬ LÝ XÓA - POST
        [HttpPost]
        public ActionResult Delete(int id)
        {
            try
            {
                var kq = db.KETQUA_PHONGVAN.Find(id);
                if (kq == null) return Json(new { success = false, message = "Không tìm thấy dữ liệu" });

                string maUV = kq.MAUV;
                db.KETQUA_PHONGVAN.Remove(kq);
                db.SaveChanges();

                // Cập nhật lại số lượng sau khi xóa
                UpdateTienDoViTri(maUV);

                return Json(new { success = true });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Lỗi khi xóa: " + ex.Message });
            }
        }

        // HÀM DÙNG CHUNG ĐỂ CẬP NHẬT TIẾN ĐỘ VỊ TRÍ TUYỂN DỤNG
        private void UpdateTienDoViTri(string maUV)
        {
            try
            {
                
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Lỗi UpdateTienDoViTri: " + ex.Message);
            }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
        [HttpPost]
        
        public JsonResult SendEmailResult(int id)
        {
            try
            {
                // 1. Lấy thông tin kết quả và thông tin ứng viên kèm theo
                var kq = db.KETQUA_PHONGVAN.Include(k => k.UNGVIEN).FirstOrDefault(k => k.MAPV == id);

                if (kq == null || kq.UNGVIEN == null)
                    return Json(new { success = false, message = "Không tìm thấy dữ liệu ứng viên!" });

                string targetEmail = kq.UNGVIEN.EMAIL;
                if (string.IsNullOrEmpty(targetEmail))
                    return Json(new { success = false, message = "Ứng viên này không có địa chỉ Email!" });

              
              
                bool laDau = (kq.DIEM >= 5 || kq.KETQUA.Trim().Equals("Đậu", StringComparison.OrdinalIgnoreCase));
                string mauChuDao = laDau ? "#28a745" : "#dc3545";
                string tieuDeThongBao = laDau ? "CHÚC MỪNG BẠN ĐÃ TRÚNG TUYỂN" : "THÔNG BÁO KẾT QUẢ PHỎNG VẤN";

                string subject = "THÔNG BÁO KẾT QUẢ PHỎNG VẤN - PHÒNG NHÂN SỰ ABC";

              
                string body = $@"
        <div style='font-family: Arial, sans-serif; line-height: 1.6; color: #333; max-width: 600px; margin: 0 auto; border: 1px solid #ddd; border-radius: 10px; overflow: hidden;'>
            <div style='background-color: {mauChuDao}; color: white; padding: 20px; text-align: center;'>
                <h1 style='margin: 0; font-size: 24px;'>{tieuDeThongBao}</h1>
            </div>
            <div style='padding: 30px;'>
                <p>Thân chào <strong>{kq.UNGVIEN.HOTEN}</strong>,</p>
                <p>Lời đầu tiên, Ban Nhân sự công ty xin cảm ơn bạn đã dành thời gian quan tâm và tham gia quy trình tuyển dụng của chúng tôi.</p>
                
                <div style='background-color: #f9f9f9; border-left: 4px solid {mauChuDao}; padding: 15px; margin: 20px 0;'>
                    <p style='margin: 5px 0;'><strong>Vị trí ứng tuyển:</strong> {kq.UNGVIEN.VITRITUYENDUNG?.TENVT ?? "Ứng viên tiềm năng"}</p>
                    <p style='margin: 5px 0;'><strong>Điểm đánh giá:</strong> <span style='color: {mauChuDao}; font-weight: bold;'>{kq.DIEM}</span></p>
                    <p style='margin: 5px 0;'><strong>Nhận xét:</strong> {(string.IsNullOrEmpty(kq.NHANXET) ? "Chưa có nhận xét cụ thể" : kq.NHANXET)}</p>
                </div>";

                if (laDau)
                {
                    body += $@"
                <p>Dựa trên kết quả phỏng vấn xuất sắc, chúng tôi rất vui mừng mời bạn gia nhập đội ngũ của công ty. Chúng tôi tin rằng năng lực của bạn sẽ đóng góp rất lớn vào sự phát triển chung.</p>
                <p>Bộ phận nhân sự sẽ liên hệ trực tiếp với bạn qua điện thoại trong vòng 24h tới để trao đổi chi tiết về ngày nhận việc.</p>";
                }
                else
                {
                    body += $@"
                <p>Cảm ơn bạn đã tham gia phỏng vấn, chúng tôi đánh giá cao năng lực của bạn. Tuy nhiên, rất tiếc hiện tại bạn chưa phù hợp với vị trí này.</p>
                <p>Chúng tôi sẽ lưu giữ hồ sơ của bạn và hy vọng có cơ hội hợp tác cùng bạn trong những đợt tuyển dụng tiếp theo.</p>
                <p>Chúc bạn sớm tìm được công việc như ý và thành công.</p>";
                }

                body += @"
                <hr style='border: 0; border-top: 1px solid #eee; margin: 30px 0;'>
                <p style='font-size: 13px; color: #777;'>Đây là email tự động từ hệ thống Quản trị Nhân sự. Vui lòng không phản hồi trực tiếp vào email này.</p>
            </div>
            <div style='background-color: #f1f1f1; padding: 15px; text-align: center; font-size: 12px; color: #888;'>
                &copy; 2026 - Bộ phận Tuyển dụng QLNS-ABC <br>
                Địa chỉ: Số 06, Trần Văn Ơn, Phú Hòa, Thủ Dầu Một
            </div>
        </div>";

                // 4. Gửi Email qua SMTP Gmail
                var fromAddress = new MailAddress("ktrinh084@gmail.com", "Phòng Nhân Sự ABC");
                var toAddress = new MailAddress(targetEmail);
                const string fromPassword = "fwnnhfgtzgqpazpa"; 

                var smtp = new SmtpClient
                {
                    Host = "smtp.gmail.com",
                    Port = 587,
                    EnableSsl = true,
                    DeliveryMethod = SmtpDeliveryMethod.Network,
                    UseDefaultCredentials = false,
                    Credentials = new NetworkCredential(fromAddress.Address, fromPassword)
                };

                using (var message = new MailMessage(fromAddress, toAddress)
                {
                    Subject = subject,
                    Body = body,
                    IsBodyHtml = true, 
                    BodyEncoding = System.Text.Encoding.UTF8
                })
                {
                    smtp.Send(message);
                }

                return Json(new { success = true, message = "Đã gửi mail thông báo thành công!" });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Lỗi hệ thống: " + ex.Message });
            }
        }
    }
}